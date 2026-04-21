import axios from "axios";

const API_BASE_URL = "http://localhost:8080";
const SESSION_AUTH = "authHeader";
const SESSION_ROLE = "role";
const SESSION_USER = "user";

export function getApiBaseUrl() {
  return API_BASE_URL;
}

export function getRole() {
  return sessionStorage.getItem(SESSION_ROLE);
}

export function getUser() {
  return sessionStorage.getItem(SESSION_USER);
}

export function getAuthHeader() {
  return sessionStorage.getItem(SESSION_AUTH);
}

export function isAuthenticated() {
  return Boolean(getAuthHeader() && getRole());
}

export function logout() {
  sessionStorage.clear();
}

function buildBasicAuth(username, password) {
  return `Basic ${window.btoa(`${username}:${password}`)}`;
}

function saveSession({ username, role, authHeader }) {
  sessionStorage.setItem(SESSION_USER, username);
  sessionStorage.setItem(SESSION_ROLE, role);
  sessionStorage.setItem(SESSION_AUTH, authHeader);
}

export async function loginAndDetectRole(username, password) {
  const authHeader = buildBasicAuth(username, password);
  const loginClient = axios.create({
    baseURL: API_BASE_URL,
    headers: {
      Authorization: authHeader,
    },
  });

  // Validate credentials via user endpoint first.
  await loginClient.get("/api/user/profile");

  let role = "USER";

  try {
    await loginClient.get("/api/admin/dashboard");
    role = "ADMIN";
  } catch (error) {
    const status = error?.response?.status;

    if (status !== 401 && status !== 403) {
      throw error;
    }
  }

  saveSession({ username, role, authHeader });

  return { role };
}
