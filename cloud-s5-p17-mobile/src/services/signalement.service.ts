import api from './api';

export interface Signalement {
  id?: number;
  title: string;
  description?: string;
  latitude: number;
  longitude: number;
  status?: string;
  surfaceM2?: number;
  budgetAr?: number;
  entreprise?: string;
  userUid?: string;
  userEmail?: string;
  createdAt?: string;
}

export interface SignalementCreateRequest {
  title: string;
  description?: string;
  latitude: number;
  longitude: number;
  surfaceM2?: number;
  budgetAr?: number;
  entreprise?: string;
}

export const signalementService = {
  async getAll(mine = false): Promise<Signalement[]> {
    const { data } = await api.get('/api/signalements', {
      params: mine ? { mine: true } : {},
    });
    return data;
  },

  async create(payload: SignalementCreateRequest): Promise<Signalement> {
    const { data } = await api.post('/api/signalements', payload);
    return data;
  },

  async update(id: number, payload: Partial<Signalement>): Promise<Signalement> {
    const { data } = await api.patch(`/api/signalements/${id}`, payload);
    return data;
  },

  async getSummary() {
    const { data } = await api.get('/api/signalements/summary');
    return data;
  },
};
