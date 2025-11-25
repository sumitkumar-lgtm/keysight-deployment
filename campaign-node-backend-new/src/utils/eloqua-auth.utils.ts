
export function getEloquaAxiosConfig(user: string, password: string) {
  const token = getEloquaAuthHeader(user, password);
  return {
    headers: {
      Authorization: `Basic ${token}`,
      "Content-Type": "application/json",
      Accept: "application/json",
    },
    maxRedirects: 0,
    validateStatus: (status: number) => status < 400,
  };
}

export function getEloquaAuthHeader(user: string, password: string) {
  const authString = `${user}:${password}`;
  return Buffer.from(authString).toString('base64');
};
