import config from '../configs/config';
import jwt, { JwtPayload } from 'jsonwebtoken';
import { tokenType } from '../constants/token.type';


export const generateToken = (payload: any, type: string) => {
  const expiresIn = type === tokenType.ACCESS_TOKEN
      ? Number(config.accessTokenValue)
      : Number(config.refreshTokenValue);
      
  return jwt.sign({ ...payload, tokenType: type }, process.env.JWT_SECRET_KEY || 'your-secret', {
    expiresIn: `${expiresIn}m`,
  });
};

export const verifyJwtToken = (token: string): JwtPayload | null => {
  try {
return jwt.verify(token, process.env.JWT_SECRET_KEY || 'your-secret') as JwtPayload;
  } catch (err) {
    return null;
  }
};