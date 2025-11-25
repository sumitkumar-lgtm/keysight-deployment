export const ROLES = {
    EMPLOYEE: 'employee',
    MANAGER: 'manager',
    ADMIN: 'admin',
  } as const;
  
export type Role = (typeof ROLES)[keyof typeof ROLES]