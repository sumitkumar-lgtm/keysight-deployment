export interface Invitation {
  id: string;
  email: string;
  role: 'employee' | 'manager' | 'admin';
  token: string;
  expiresAt: Date;
  isAccepted: boolean;
  createdAt: Date;
}