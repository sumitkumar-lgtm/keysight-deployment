import type { Connection } from "mongoose";
import config from "../src/configs/config";
import bcrypt from 'bcrypt';
import { generateToken } from '../src/utils/jwt';
import { tokenType } from '../src/constants/token.type';

export async function up(connection: Connection): Promise<void> {
  const password = await bcrypt.hash(config.campaign_profile_pwd, 10);
  const payload = { email: config.campaign_profile_user, role: 'admin' };
  const refreshToken = generateToken(payload, tokenType.REFRESH_TOKEN);


  const userPayload: Record<string, any> = {
    email: config.campaign_profile_user,
    password,
    refreshToken,
    role: 'admin',
    firstName: 'Admin',
    lastName: 'User',
    isAccepted: true,
    tokenExpiry: new Date(Date.now() + 20000 * 60000),
    ssoEnabled: false,
    isPasswordEnabled: true,
    isPolicyAccepted: false,
    isDeleted: false,
    isExportEnabled: true
  };

  await connection.collection("users").insertOne(userPayload);
}

export async function down(connection: Connection): Promise<void> {
  await connection.collection("users").deleteOne({
    email: config.campaign_profile_user
  });
}
