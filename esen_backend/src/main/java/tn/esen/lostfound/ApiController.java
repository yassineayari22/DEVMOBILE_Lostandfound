package tn.esen.lostfound;

import org.springframework.http.HttpStatus;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.regex.Pattern;

@RestController
@RequestMapping("/api")
@CrossOrigin(origins = "*")
public class ApiController {

    private static final Pattern ESEN_EMAIL = Pattern.compile("^[a-z0-9._%+-]+@esen\\.tn$");

    private final UserRepository users;
    private final PostRepository posts;
    private final MessageRepository messages;
    private final BCryptPasswordEncoder encoder = new BCryptPasswordEncoder();

    public ApiController(UserRepository users, PostRepository posts, MessageRepository messages) {
        this.users = users;
        this.posts = posts;
        this.messages = messages;
    }

    private static ResponseEntity<?> error(HttpStatus status, String msg) {
        return ResponseEntity.status(status).body(Map.of("error", msg));
    }

    // ---------- COMPTES ----------
    @PostMapping("/auth/register")
    public ResponseEntity<?> register(@RequestBody User u) {
        if (u.email == null || u.password == null || u.name == null || u.name.isBlank())
            return error(HttpStatus.BAD_REQUEST, "Champs manquants");
        u.email = u.email.trim().toLowerCase();
        if (!ESEN_EMAIL.matcher(u.email).matches())
            return error(HttpStatus.BAD_REQUEST, "Seules les adresses @esen.tn sont acceptées");
        if (u.password.length() < 6)
            return error(HttpStatus.BAD_REQUEST, "Mot de passe trop court (minimum 6 caractères)");
        if (users.findByEmail(u.email).isPresent())
            return error(HttpStatus.CONFLICT, "Un compte existe déjà avec cet email");
        u.id = null;
        u.name = u.name.trim();
        u.password = encoder.encode(u.password);
        return ResponseEntity.ok(users.save(u));
    }

    @PostMapping("/auth/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> body) {
        String email = body.getOrDefault("email", "").trim().toLowerCase();
        String password = body.getOrDefault("password", "");
        var user = users.findByEmail(email);
        if (user.isEmpty())
            return error(HttpStatus.UNAUTHORIZED, "Aucun compte avec cet email. Créez d'abord un compte");
        if (!encoder.matches(password, user.get().password))
            return error(HttpStatus.UNAUTHORIZED, "Mot de passe incorrect");
        return ResponseEntity.ok(user.get());
    }

    // ---------- ANNONCES (visibles par tous les étudiants) ----------
    @GetMapping("/posts")
    public List<Post> allPosts() {
        return posts.findAllByOrderByCreatedAtDesc();
    }

    @PostMapping("/posts")
    public ResponseEntity<?> createPost(@RequestBody Post p) {
        var author = users.findById(p.authorId == null ? -1L : p.authorId);
        if (author.isEmpty()) return error(HttpStatus.UNAUTHORIZED, "Utilisateur inconnu");
        p.id = null;
        p.authorName = author.get().name;
        p.createdAt = java.time.LocalDateTime.now();
        return ResponseEntity.ok(posts.save(p));
    }

    @DeleteMapping("/posts/{id}")
    public ResponseEntity<?> deletePost(@PathVariable Long id, @RequestParam Long userId) {
        var post = posts.findById(id);
        if (post.isEmpty()) return error(HttpStatus.NOT_FOUND, "Annonce introuvable");
        if (!post.get().authorId.equals(userId)) return error(HttpStatus.FORBIDDEN, "Vous ne pouvez supprimer que vos annonces");
        posts.delete(post.get());
        return ResponseEntity.ok(Map.of("deleted", true));
    }

    // ---------- MESSAGES ----------
    @PostMapping("/messages")
    public ResponseEntity<?> send(@RequestBody Message m) {
        var post = posts.findById(m.postId == null ? -1L : m.postId);
        var sender = users.findById(m.senderId == null ? -1L : m.senderId);
        if (post.isEmpty() || sender.isEmpty())
            return error(HttpStatus.BAD_REQUEST, "Annonce ou utilisateur introuvable");
        Long receiverId = m.receiverId != null ? m.receiverId : post.get().authorId;
        var receiver = users.findById(receiverId);
        if (receiver.isEmpty()) return error(HttpStatus.BAD_REQUEST, "Destinataire introuvable");
        if (receiverId.equals(m.senderId)) return error(HttpStatus.BAD_REQUEST, "Vous ne pouvez pas vous écrire à vous-même");
        if (m.content == null || m.content.isBlank()) return error(HttpStatus.BAD_REQUEST, "Message vide");
        m.id = null;
        m.senderName = sender.get().name;
        m.receiverId = receiverId;
        m.receiverName = receiver.get().name;
        m.postTitle = post.get().title;
        m.createdAt = java.time.LocalDateTime.now();
        return ResponseEntity.ok(messages.save(m));
    }

    @GetMapping("/messages/user/{userId}")
    public List<Message> userMessages(@PathVariable Long userId) {
        return messages.findByReceiverIdOrSenderIdOrderByCreatedAtDesc(userId, userId);
    }
}
