package mg.uem.mg.clouds5p17authapi.entity;

import jakarta.persistence.*;
import java.time.Instant;

@Entity
@Table(name = "signalement_historique")
public class SignalementHistorique {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    @Column(name = "signalement_id", nullable = false)
    private Long signalementId;

    @Column(length = 50, nullable = false)
    private String status;

    @Column(name = "date_changement", nullable = false)
    private Instant dateChangement;

    @Column(name = "commentaire", columnDefinition = "TEXT")
    private String commentaire;

    @PrePersist
    protected void onCreate() {
        if (dateChangement == null) {
            dateChangement = Instant.now();
        }
    }

    // Constructeurs
    public SignalementHistorique() {}

    public SignalementHistorique(Long signalementId, String status) {
        this.signalementId = signalementId;
        this.status = status;
        this.dateChangement = Instant.now();
    }

    public SignalementHistorique(Long signalementId, String status, String commentaire) {
        this.signalementId = signalementId;
        this.status = status;
        this.commentaire = commentaire;
        this.dateChangement = Instant.now();
    }

    // Getters et Setters
    public Long getId() {
        return id;
    }

    public void setId(Long id) {
        this.id = id;
    }

    public Long getSignalementId() {
        return signalementId;
    }

    public void setSignalementId(Long signalementId) {
        this.signalementId = signalementId;
    }

    public String getStatus() {
        return status;
    }

    public void setStatus(String status) {
        this.status = status;
    }

    public Instant getDateChangement() {
        return dateChangement;
    }

    public void setDateChangement(Instant dateChangement) {
        this.dateChangement = dateChangement;
    }

    public String getCommentaire() {
        return commentaire;
    }

    public void setCommentaire(String commentaire) {
        this.commentaire = commentaire;
    }

    /**
     * Retourne le pourcentage d'avancement pour ce statut
     */
    public int getAvancement() {
        if (status == null) return 0;
        return switch (status) {
            case "EN_COURS" -> 50;
            case "TERMINE" -> 100;
            default -> 0;
        };
    }
}
