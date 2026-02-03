package mg.uem.mg.clouds5p17authapi.repository;

import java.util.List;
import java.util.Optional;

import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import mg.uem.mg.clouds5p17authapi.entity.SignalementHistorique;

@Repository
public interface SignalementHistoriqueRepository extends JpaRepository<SignalementHistorique, Long> {
    
    /**
     * Récupère tout l'historique d'un signalement, trié par date
     */
    List<SignalementHistorique> findBySignalementIdOrderByDateChangementAsc(Long signalementId);
    
    /**
     * Récupère le dernier changement de statut d'un signalement
     */
    Optional<SignalementHistorique> findFirstBySignalementIdOrderByDateChangementDesc(Long signalementId);
    
    /**
     * Récupère l'entrée pour un statut spécifique d'un signalement
     */
    Optional<SignalementHistorique> findFirstBySignalementIdAndStatusOrderByDateChangementDesc(Long signalementId, String status);
    
    /**
     * Compte le nombre de changements de statut pour un signalement
     */
    long countBySignalementId(Long signalementId);
}
