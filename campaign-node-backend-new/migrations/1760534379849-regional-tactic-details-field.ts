import type { Connection } from 'mongoose';

export async function up(connection: Connection): Promise<void> {
  await connection.collection('users').updateMany(
    { role: "manager" }, // only for managers
    [
      {
        $set: {
          regionalTacticsDetails: {
            $cond: [
              { $and: [{ $ifNull: ["$regionalTacticsDetails", true] }, { $ifNull: ["$tactic", false] }] },
              [], // if tactic exists and regionalTacticsDetails doesn't ___>>> set empty array
              "$regionalTacticsDetails" // otherwise keep existing
            ]
          }
        }
      },
      { $unset: "tactic" }
    ]
  );
}
