package mg.uem.mg.clouds5p17authapi.dto;

import java.time.Instant;
import java.util.List;

public record SignalementResponse(
        Long id,
        String title,
        String description,
        Double latitude,
        Double longitude,
        String status,
        Double surfaceM2,
        Double budgetAr,
        String entreprise,
        String userUid,
        String userEmail,
        Instant createdAt,
        int avancement,
        List<HistoriqueEntry> historique
) {
    /**
     * Entrée dans l'historique des changements de statut
     */
    public record HistoriqueEntry(
            String status,
            int avancement,
            Instant dateChangement,
            String commentaire
    ) {}
}
