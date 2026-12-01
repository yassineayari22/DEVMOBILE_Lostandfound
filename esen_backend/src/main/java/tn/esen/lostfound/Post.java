package tn.esen.lostfound;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
public class Post {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;
    public String type;          // "LOST" ou "FOUND"
    public String title;
    public String category;
    public String location;
    public String date;          // date de l'objet, ex: 22/11/2026
    @Column(length = 2000)
    public String description;
    public String contact;
    @Lob
    public String image;         // image en base64 (optionnelle)
    public Long authorId;
    public String authorName;
    public LocalDateTime createdAt = LocalDateTime.now();
}
