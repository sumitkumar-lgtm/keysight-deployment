import type { Connection } from "mongoose";
import usersToInsert from '../src/shared/seed-users.json'

export async function up(connection: Connection): Promise<void> {
  // Insert or update the two specific users
  for (const user of usersToInsert) {
    await connection.collection("users").updateOne(
      { email: user.email }, 
      { $set: user },        
      { upsert: true }      
    );
  }

  //Update all other users (who don’t already have the field)
  await connection.collection("users").updateMany(
    { muteNotification: { $exists: false } },
    { $set: { muteNotification: false } }   
  );
}