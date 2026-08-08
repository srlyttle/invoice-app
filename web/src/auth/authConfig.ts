export const authConfig = {
  domain: import.meta.env.VITE_COGNITO_DOMAIN as string,
  clientId: import.meta.env.VITE_COGNITO_CLIENT_ID as string,
  redirectUri: import.meta.env.VITE_REDIRECT_URI as string,
  apiEndpoint: import.meta.env.VITE_API_ENDPOINT as string,
};
