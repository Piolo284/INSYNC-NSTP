import { api } from './client';

export const passwordResetApi = {
  list: (params) => api.get('/password-reset-requests', params),
};
