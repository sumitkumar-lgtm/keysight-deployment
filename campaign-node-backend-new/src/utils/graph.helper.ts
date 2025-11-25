// // File: utils/graphHelper.ts
// import { Client } from '@microsoft/microsoft-graph-client';
// import 'isomorphic-fetch';
// import { getToken } from './tokenHelper';

// export const createGraphEvent = async (model: any) => {
//   const token = await getToken();
//   const client = Client.init({
//     authProvider: done => done(null, token),
//   });

//   const event = {
//     subject: model.eventName,
//     body: {
//       contentType: 'text',
//       content: model.summary,
//     },
//     start: {
//       dateTime: model.startTime,
//       timeZone: 'UTC',
//     },
//     end: {
//       dateTime: new Date(new Date(model.startTime).getTime() + 30 * 60000).toISOString(),
//       timeZone: 'UTC',
//     },
//     attendees: [
//       {
//         emailAddress: { address: model.email },
//         type: 'required',
//       },
//     ],
//     isOnlineMeeting: true,
//     onlineMeetingProvider: 'teamsForBusiness',
//   };

//   await client.api(`/users/${"ArmanKapoor@Thewitslab872.onmicrosoft.com"}/events`).post(event);
// };