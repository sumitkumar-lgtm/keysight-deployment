import type { Connection } from 'mongoose'

export async function up (connection: Connection): Promise<void> {
  await connection.collection('users').updateMany({ isDeleted: { $exists: false } }, { $set: { isDeleted: false } });
}

export async function down (connection: Connection): Promise<void> {
  await connection.collection('users').updateMany({ isDeleted: { $exists: true } }, { $unset: { isDeleted: '' } });
}
