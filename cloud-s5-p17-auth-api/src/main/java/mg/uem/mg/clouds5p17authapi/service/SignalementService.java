package mg.uem.mg.clouds5p17authapi.service;

import java.util.List;
import java.util.Optional;

import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.stereotype.Service;

import mg.uem.mg.clouds5p17authapi.dto.SignalementCreateRequest;
import mg.uem.mg.clouds5p17authapi.dto.SignalementUpdateRequest;
import mg.uem.mg.clouds5p17authapi.entity.Signalement;
import mg.uem.mg.clouds5p17authapi.entity.SignalementHistorique;
import mg.uem.mg.clouds5p17authapi.repository.SignalementHistoriqueRepository;
import mg.uem.mg.clouds5p17authapi.repository.SignalementRepository;

@Service
public class SignalementService {

    private static final Logger log = LoggerFactory.getLogger(SignalementService.class);

    private final SignalementRepository repository;
    private final SignalementHistoriqueRepository historiqueRepository;
    private final FirebaseService firebaseService;

    public SignalementService(SignalementRepository repository, 
                              SignalementHistoriqueRepository historiqueRepository,
                              FirebaseService firebaseService) {
        this.repository = repository;
        this.historiqueRepository = historiqueRepository;
        this.firebaseService = firebaseService;
    }

    public List<Signalement> listAll() {
        return repository.findAll();
    }

    public List<Signalement> listByUserUid(String userUid) {
        return repository.findByUserUid(userUid);
    }

    public List<SignalementHistorique> getHistorique(Long signalementId) {
        return historiqueRepository.findBySignalementIdOrderByDateChangementAsc(signalementId);
    }

    public Signalement create(SignalementCreateRequest request, String userUid, String userEmail) {
        Signalement entity = new Signalement();
        entity.setTitle(request.title());
        entity.setDescription(request.description());
        entity.setLatitude(request.latitude());
        entity.setLongitude(request.longitude());
        entity.setSurfaceM2(request.surfaceM2());
        entity.setBudgetAr(request.budgetAr());
        entity.setEntreprise(request.entreprise());
        entity.setStatus("NOUVEAU");
        entity.setUserUid(userUid);
        entity.setUserEmail(userEmail);
        Signalement saved = repository.save(entity);
        
        // Insérer l'historique initial avec statut NOUVEAU
        historiqueRepository.save(new SignalementHistorique(saved.getId(), "NOUVEAU", "Création du signalement"));
        
        // Synchronisation automatique vers Firebase pour le mobile
        // Le web utilise Firebase en temps réel
        try {
            String firebaseId = firebaseService.saveSignalement(saved);
            if (firebaseId != null) {
                saved.setFirebaseId(firebaseId);
                saved.setSyncedToFirebase(true);
                saved = repository.save(saved);
            }
        } catch (Exception e) {
            log.warn("Impossible de synchroniser vers Firebase (mode offline?): {}", e.getMessage());
        }
        
        return saved;
    }

    public Optional<Signalement> update(Long id, SignalementUpdateRequest request) {
        return repository.findById(id).map(signalement -> {
            String oldStatus = signalement.getStatus();
            
            if (request.title() != null) {
                signalement.setTitle(request.title());
            }
            if (request.description() != null) {
                signalement.setDescription(request.description());
            }
            if (request.status() != null && !request.status().equals(oldStatus)) {
                signalement.setStatus(request.status());
                // Insérer une nouvelle entrée dans l'historique
                historiqueRepository.save(new SignalementHistorique(id, request.status()));
            }
            if (request.surfaceM2() != null) {
                signalement.setSurfaceM2(request.surfaceM2());
            }
            if (request.budgetAr() != null) {
                signalement.setBudgetAr(request.budgetAr());
            }
            if (request.entreprise() != null) {
                signalement.setEntreprise(request.entreprise());
            }
            Signalement saved = repository.save(signalement);
            
            // Synchronisation automatique vers Firebase
            try {
                String firebaseId = firebaseService.saveSignalement(saved);
                if (firebaseId != null) {
                    saved.setFirebaseId(firebaseId);
                    saved.setSyncedToFirebase(true);
                    saved = repository.save(saved);
                }
            } catch (Exception e) {
                log.warn("Impossible de synchroniser vers Firebase (mode offline?): {}", e.getMessage());
            }
            
            return saved;
        });
    }
}
