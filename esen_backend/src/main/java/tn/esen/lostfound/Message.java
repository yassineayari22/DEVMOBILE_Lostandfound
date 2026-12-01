package tn.esen.lostfound;

import jakarta.persistence.*;
import java.time.LocalDateTime;

@Entity
public class Message {
    @Id @GeneratedValue(strategy = GenerationType.IDENTITY)
    public Long id;
    public Long postId;
    public String postTitle;
    public Long senderId;
    public String senderName;
    public Long receiverId;
    public String receiverName;
    @Column(length = 2000)
    public String content;
    public LocalDateTime createdAt = LocalDateTime.now();
}
