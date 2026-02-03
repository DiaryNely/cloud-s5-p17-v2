package mg.uem.mg.clouds5p17authapi.dto;

public record SignalementUpdateRequest(
        String title,
        String description,
        String status,
        Double surfaceM2,
        Double budgetAr,
        String entreprise
) {
}
