package tn.esen.lostfound;

import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;
import java.util.Optional;

interface UserRepository extends JpaRepository<User, Long> {
    Optional<User> findByEmail(String email);
}

interface PostRepository extends JpaRepository<Post, Long> {
    List<Post> findAllByOrderByCreatedAtDesc();
}

interface MessageRepository extends JpaRepository<Message, Long> {
    List<Message> findByReceiverIdOrSenderIdOrderByCreatedAtDesc(Long receiverId, Long senderId);
}
