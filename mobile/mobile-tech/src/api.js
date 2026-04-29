const API_BASE_URL = 'http://192.168.1.144:8000/api/mobile';

let accessToken = null;

export function setToken(token) {
  accessToken = token;
}

async function request(path, options = {}) {
  const headers = {
    'Content-Type': 'application/json',
    ...(options.headers || {}),
  };

  if (accessToken) {
    headers.Authorization = `Bearer ${accessToken}`;
  }

  const response = await fetch(`${API_BASE_URL}${path}`, {
    ...options,
    headers,
  });

  const body = await response.json().catch(() => ({}));

  if (!response.ok) {
    throw new Error(body.message || 'API request failed');
  }

  return body;
}

export function login(email, password, deviceName = 'mobile-tech-app') {
  return request('/login', {
    method: 'POST',
    body: JSON.stringify({
      email,
      password,
      device_name: deviceName,
    }),
  });
}

export function logout() {
  return request('/logout', { method: 'POST' });
}

export function getMe() {
  return request('/me');
}

export function getActiveMissions() {
  return request('/missions/active');
}

export function getCompletedMissions() {
  return request('/missions/completed');
}

export function getMissionDetails(missionId) {
  return request(`/missions/${missionId}`);
}

export function getNotifications() {
  return request('/notifications');
}
