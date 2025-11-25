import type { Connection } from "mongoose";

export async function up(connection: Connection): Promise<void> {
  //Update all template (who don’t already have the field)
  await connection.collection("campaigns").updateMany(
  { tactic: { $type: "string" } }, // only touch documents where tactic is a string
  [
    {
      $set: {
        tactic: { $trim: { input: "$tactic" } },
      },
    },
  ]  );
}

export async function down(connection: Connection): Promise<void> {
  await connection.collection("campaigns").updateMany(
  { tacticOriginal: { $exists: true } },
  [
    {
      $set: {
        tactic: "$tacticOriginal",  // restore from backup
      },
      $unset: "tacticOriginal",
    },
  ]
);

}