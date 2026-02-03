import React, { useEffect, useState } from "react";
import api from "../api/client.js";
import { fetchSignalements, updateSignalement } from "../api/signalements.js";
import useFirebaseUsers from "../hooks/useFirebaseUsers.js";
import useFirebaseSignalements from "../hooks/useFirebaseSignalements.js";

const STATUSES = ["NOUVEAU", "EN_COURS", "TERMINE"];

export default function Admin() {
  // Utiliser les hooks Firebase pour les données en temps réel
  const { users: firebaseUsers, loading: firebaseLoading, error: firebaseError } = useFirebaseUsers();
  const { markers: firebaseSignalements, loading: firebaseSignalementsLoading, error: firebaseSignalementsError } = useFirebaseSignalements();
  const [users, setUsers] = useState([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState(null);
  const [signalements, setSignalements] = useState([]);
  const [signalementsLoading, setSignalementsLoading] = useState(true);
  const [signalementsError, setSignalementsError] = useState(null);
  const [edits, setEdits] = useState({});
  
  // État pour la création d'utilisateur
  const [showUserForm, setShowUserForm] = useState(false);
  const [userForm, setUserForm] = useState({
    email: "",
    password: "",
    role: "USER"
  });
  const [userFormError, setUserFormError] = useState(null);
  const [userFormMessage, setUserFormMessage] = useState(null);

  // État pour la modification d'utilisateur
  const [editingUser, setEditingUser] = useState(null);
  const [userEdits, setUserEdits] = useState({});
  
  // État pour la synchronisation Firebase
  const [syncLoading, setSyncLoading] = useState(false);
  const [syncMessage, setSyncMessage] = useState(null);
  const [syncError, setSyncError] = useState(null);

  // Synchroniser automatiquement les utilisateurs de Firebase
  useEffect(() => {
    if (firebaseUsers) {
      setUsers(firebaseUsers);
      setLoading(firebaseLoading);
      setError(firebaseError);
    }
  }, [firebaseUsers, firebaseLoading, firebaseError]);

  // Synchroniser automatiquement les signalements de Firebase
  useEffect(() => {
    if (firebaseSignalements) {
      // Transformer le format Firebase vers le format attendu par Admin
      const transformed = firebaseSignalements.map(sig => ({
        id: sig.id,
        title: sig.title,
        description: sig.description,
        latitude: sig.lat,
        longitude: sig.lng,
        status: sig.status,
        surfaceM2: sig.surface,
        budgetAr: sig.budget,
        entreprise: sig.company,
        userEmail: sig.userEmail,
        createdAt: sig.date
      }));
      setSignalements(transformed);
      setSignalementsLoading(firebaseSignalementsLoading);
      setSignalementsError(firebaseSignalementsError);
    }
  }, [firebaseSignalements, firebaseSignalementsLoading, firebaseSignalementsError]);

  const blockUser = async (uid) => {
    await api.post(`/api/admin/users/${uid}/block`);
    // Firebase se met à jour automatiquement
  };

  const unblockUser = async (uid) => {
    await api.post(`/api/admin/users/${uid}/unblock`);
    // Firebase se met à jour automatiquement
  };

  const createUser = async (event) => {
    event.preventDefault();
    setUserFormError(null);
    setUserFormMessage(null);
    
    try {
      await api.post("/api/admin/users", {
        email: userForm.email,
        password: userForm.password,
        role: userForm.role
      });
      
      setUserFormMessage("✅ Utilisateur créé avec succès");
      setUserForm({ email: "", password: "", role: "USER" });
      setShowUserForm(false);
      // Firebase se met à jour automatiquement
    } catch (err) {
      setUserFormError(err?.response?.data?.error || "Impossible de créer l'utilisateur");
    }
  };

  const updateUser = async (uid) => {
    const payload = userEdits[uid];
    if (!payload) return;
    
    try {
      await api.patch(`/api/admin/users/${uid}`, payload);
      setEditingUser(null);
      setUserEdits({});
      // Firebase se met à jour automatiquement
    } catch (err) {
      setError(err?.response?.data?.error || "Modification impossible");
    }
  };

  const deleteUser = async (uid) => {
    if (!confirm("Êtes-vous sûr de vouloir supprimer cet utilisateur ?")) return;
    
    try {
      await api.delete(`/api/admin/users/${uid}`);
      // Firebase se met à jour automatiquement
    } catch (err) {
      setError(err?.response?.data?.error || "Suppression impossible");
    }
  };
  
  const syncToFirebase = async () => {
    if (!confirm("Voulez-vous synchroniser tous les utilisateurs non synchronisés vers Firebase ?")) return;
    
    setSyncLoading(true);
    setSyncError(null);
    setSyncMessage(null);
    
    try {
      const { data } = await api.post("/api/admin/sync-to-firebase");
      setSyncMessage(`✅ ${data.syncedCount || 0} utilisateur(s) synchronisé(s) avec succès !`);
      // Firebase se met à jour automatiquement
    } catch (err) {
      setSyncError(err?.response?.data?.error || "Erreur lors de la synchronisation");
    } finally {
      setSyncLoading(false);
    }
  };

  const onUserEditChange = (uid, field, value) => {
    setUserEdits((prev) => ({
      ...prev,
      [uid]: {
        ...prev[uid],
        [field]: value
      }
    }));
  };

  const onEditChange = (id, field, value) => {
    setEdits((prev) => ({
      ...prev,
      [id]: {
        ...prev[id],
        [field]: value
      }
    }));
  };

  const saveSignalement = async (signalement) => {
    const payload = edits[signalement.id];
    if (!payload) return;
    try {
      await updateSignalement(signalement.id, payload);
      // Firebase se met à jour automatiquement
    } catch (err) {
      setSignalementsError(err?.response?.data?.error || "Mise à jour impossible");
    }
  };

  useEffect(() => {
    // Tout est géré par Firebase en temps réel
  }, []);

  return (
    <div className="grid">
      <section className="card" style={{ gridColumn: "1 / -1" }}>
        <div style={{ display: "flex", justifyContent: "space-between", alignItems: "center", marginBottom: 20, flexWrap: "wrap", gap: "12px" }}>
          <h2>👥 Gestion des utilisateurs</h2>
          <div style={{ display: "flex", gap: "12px", flexWrap: "wrap" }}>
            <button 
              className="warning" 
              onClick={syncToFirebase}
              disabled={syncLoading}
            >
              {syncLoading ? "⏳ Synchronisation..." : "🔄 Synchroniser vers Firebase"}
            </button>
            <button 
              className="primary" 
              onClick={() => setShowUserForm(!showUserForm)}
            >
              {showUserForm ? "❌ Annuler" : "➕ Créer un utilisateur"}
            </button>
          </div>
        </div>
        
        {syncMessage && <div className="alert success">{syncMessage}</div>}
        {syncError && <div className="alert error">{syncError}</div>}

        {showUserForm && (
          <div className="card" style={{ backgroundColor: "var(--gray-50)", marginBottom: 20 }}>
            <h3>✨ Créer un nouvel utilisateur</h3>
            {userFormError && <div className="alert error">{userFormError}</div>}
            {userFormMessage && <div className="alert success">{userFormMessage}</div>}
            
            <form className="form" onSubmit={createUser}>
              <div className="form-group">
                <label className="form-label">Email *</label>
                <input
                  type="email"
                  placeholder="utilisateur@example.com"
                  value={userForm.email}
                  onChange={(e) => setUserForm({ ...userForm, email: e.target.value })}
                  required
                />
              </div>
              
              <div className="form-group">
                <label className="form-label">Mot de passe * (minimum 6 caractères)</label>
                <input
                  type="password"
                  placeholder="••••••••"
                  minLength={6}
                  value={userForm.password}
                  onChange={(e) => setUserForm({ ...userForm, password: e.target.value })}
                  required
                />
                <small style={{ color: "var(--gray-600)" }}>Minimum 6 caractères</small>
              </div>
              
              <div className="form-group">
                <label className="form-label">Rôle *</label>
                <select
                  value={userForm.role}
                  onChange={(e) => setUserForm({ ...userForm, role: e.target.value })}
                  required
                >
                  <option value="USER">USER - Utilisateur standard</option>
                  <option value="MANAGER">MANAGER - Administrateur</option>
                </select>
              </div>
              
              <button type="submit" className="success">🚀 Créer l'utilisateur</button>
            </form>
          </div>
        )}

        {loading && <div className="loading"><div className="spinner"></div></div>}
        {error && <div className="alert error">{error}</div>}

        {!loading && (
          <>
            <div style={{ marginBottom: 16 }}>
              <span className="badge primary">{users.length} utilisateur{users.length > 1 ? 's' : ''}</span>
            </div>
            <table className="table">
            <thead>
              <tr>
                <th>Email</th>
                <th>Nom</th>
                <th>Prénom</th>
                <th>Numéro Étudiant</th>
                <th>Rôle</th>
                <th>Statut</th>
                <th>Firebase</th>
                <th>Actions</th>
              </tr>
            </thead>
            <tbody>
              {users.map((user) => {
                const isEditing = editingUser === user.uid;
                const edit = userEdits[user.uid] || {};
                return (
                  <tr key={user.uid}>
                    <td style={{ fontFamily: "monospace", fontSize: "13px" }}>{user.email}</td>
                    <td>
                      {isEditing ? (
                        <input
                          type="text"
                          value={edit.nom ?? user.nom ?? ""}
                          onChange={(e) => onUserEditChange(user.uid, "nom", e.target.value)}
                          placeholder="Nom"
                          style={{ width: "100%" }}
                        />
                      ) : (
                        user.nom || "-"
                      )}
                    </td>
                    <td>
                      {isEditing ? (
                        <input
                          type="text"
                          value={edit.prenom ?? user.prenom ?? ""}
                          onChange={(e) => onUserEditChange(user.uid, "prenom", e.target.value)}
                          placeholder="Prénom"
                          style={{ width: "100%" }}
                        />
                      ) : (
                        user.prenom || "-"
                      )}
                    </td>
                    <td>
                      {isEditing ? (
                        <input
                          type="text"
                          value={edit.numEtu ?? user.numEtu ?? ""}
                          onChange={(e) => onUserEditChange(user.uid, "numEtu", e.target.value)}
                          placeholder="N° Étudiant"
                          style={{ width: "100%" }}
                        />
                      ) : (
                        user.numEtu || "-"
                      )}
                    </td>
                    <td>
                      {isEditing ? (
                        <select
                          value={edit.role ?? user.role}
                          onChange={(e) => onUserEditChange(user.uid, "role", e.target.value)}
                          style={{ width: "100%" }}
                        >
                          <option value="USER">USER</option>
                          <option value="MANAGER">MANAGER</option>
                        </select>
                      ) : (
                        <span className="badge primary">{user.role}</span>
                      )}
                    </td>
                    <td>
                      {user.isBlocked ? (
                        <span className="badge danger">🚫 Bloqué</span>
                      ) : (
                        <span className="badge success">✅ Actif</span>
                      )}
                    </td>
                    <td>
                      {user.syncedToFirebase ? (
                        <span className="badge success" title={`Firebase UID: ${user.firebaseUid || 'N/A'}`}>
                          ✅ Synchronisé
                        </span>
                      ) : (
                        <span className="badge warning">⏳ Non synchronisé</span>
                      )}
                    </td>
                    <td>
                      <div style={{ display: "flex", gap: "8px", flexWrap: "wrap" }}>
                        {isEditing ? (
                          <>
                            <button className="success" onClick={() => updateUser(user.uid)}>💾 Sauvegarder</button>
                            <button className="secondary" onClick={() => { setEditingUser(null); setUserEdits({}); }}>Annuler</button>
                          </>
                        ) : (
                          <>
                            <button className="primary" onClick={() => setEditingUser(user.uid)}>✏️ Modifier</button>
                            {user.isBlocked ? (
                              <button className="success" onClick={() => unblockUser(user.uid)}>🔓 Débloquer</button>
                            ) : (
                              <button className="warning" onClick={() => blockUser(user.uid)}>🔒 Bloquer</button>
                            )}
                            <button className="danger" onClick={() => deleteUser(user.uid)}>🗑️ Supprimer</button>
                          </>
                        )}
                      </div>
                    </td>
                  </tr>
                );
              })}
            </tbody>
          </table>
        </>
        )}
      </section>

      <section className="card" style={{ gridColumn: "1 / -1" }}>
        <h3>📋 Gestion des signalements</h3>
        <p style={{ color: "var(--gray-600)", marginBottom: 16 }}>Modifiez le statut, la surface, le budget et l'entreprise des signalements</p>
        
        {!signalementsLoading && (
          <div style={{ marginBottom: 16 }}>
            <span className="badge primary">{signalements.length} signalement{signalements.length > 1 ? 's' : ''}</span>
          </div>
        )}
        
        {signalementsLoading && <div className="loading"><div className="spinner"></div></div>}
        {signalementsError && <div className="alert error">{signalementsError}</div>}

        {!signalementsLoading && (
          <div style={{ overflowX: "auto" }}>
            <table className="table">
              <thead>
                <tr>
                  <th>Titre</th>
                  <th>Signalé par</th>
                  <th>Date</th>
                  <th>Statut</th>
                  <th>Surface (m²)</th>
                  <th>Budget (Ar)</th>
                  <th>Entreprise</th>
                  <th>Actions</th>
                </tr>
              </thead>
              <tbody>
                {signalements.map((item) => {
                  const edit = edits[item.id] || {};
                  const hasChanges = Object.keys(edit).length > 0;
                  return (
                    <tr key={item.id}>
                      <td>
                        <strong>{item.title}</strong>
                        {item.description && (
                          <div style={{ fontSize: "12px", color: "var(--gray-600)", marginTop: "4px" }}>
                            {item.description.length > 50 ? item.description.substring(0, 50) + "..." : item.description}
                          </div>
                        )}
                      </td>
                      <td>
                        <div style={{ fontSize: "13px" }}>
                          <div style={{ fontWeight: "600" }}>{item.userEmail}</div>
                          <div style={{ fontSize: "11px", color: "var(--gray-500)" }}>
                            {item.latitude?.toFixed(5)}, {item.longitude?.toFixed(5)}
                          </div>
                        </div>
                      </td>
                      <td style={{ fontSize: "12px", color: "var(--gray-600)" }}>
                        {item.createdAt ? new Date(item.createdAt).toLocaleDateString('fr-FR') : '-'}
                      </td>
                      <td>
                        <select
                          value={edit.status ?? item.status}
                          onChange={(e) => onEditChange(item.id, "status", e.target.value)}
                          style={{ minWidth: "120px" }}
                        >
                          {STATUSES.map((status) => (
                            <option key={status} value={status}>{status}</option>
                          ))}
                        </select>
                      </td>
                      <td>
                        <input
                          type="number"
                          step="any"
                          value={edit.surfaceM2 ?? item.surfaceM2 ?? ""}
                          onChange={(e) => onEditChange(item.id, "surfaceM2", e.target.value ? Number(e.target.value) : null)}
                          style={{ width: "100px" }}
                        />
                      </td>
                      <td>
                        <input
                          type="number"
                          step="any"
                          value={edit.budgetAr ?? item.budgetAr ?? ""}
                          onChange={(e) => onEditChange(item.id, "budgetAr", e.target.value ? Number(e.target.value) : null)}
                          style={{ width: "120px" }}
                        />
                      </td>
                      <td>
                        <input
                          type="text"
                          value={edit.entreprise ?? item.entreprise ?? ""}
                          onChange={(e) => onEditChange(item.id, "entreprise", e.target.value)}
                          style={{ minWidth: "150px" }}
                          placeholder="Nom de l'entreprise"
                        />
                      </td>
                      <td>
                        <button 
                          className={hasChanges ? "success" : "secondary"} 
                          onClick={() => saveSignalement(item)}
                          disabled={!hasChanges}
                        >
                          {hasChanges ? "💾 Enregistrer" : "Enregistrer"}
                        </button>
                      </td>
                    </tr>
                  );
                })}
              </tbody>
            </table>
          </div>
        )}
      </section>
    </div>
  );
}
