import * as admin from "firebase-admin";
import { onDocumentCreated } from "firebase-functions/v2/firestore";

admin.initializeApp();

export const notifyOnNewMessage = onDocumentCreated(
  "groups/{groupId}/messages/{messageId}",
  async (event) => {
    const messageData = event.data?.data();
    if (!messageData) return;

    const groupId = event.params.groupId;
    const senderId = messageData.senderId as string;
    const senderName = (messageData.senderName as string) || "Someone";
    const text = (messageData.text as string) || "Sent a message";

    const db = admin.firestore();
    const groupSnap = await db.collection("groups").doc(groupId).get();
    const groupData = groupSnap.data();
    if (!groupData) return;

    const groupName = (groupData.name as string) || "StudyMesh";
    const memberIds = (groupData.memberIds as string[]) || [];
    const recipientIds = memberIds.filter((uid) => uid !== senderId);
    if (recipientIds.length === 0) return;

    const userDocs = await Promise.all(
      recipientIds.map((uid) => db.collection("users").doc(uid).get())
    );

    const tokens = userDocs
      .map((doc) => doc.data()?.fcmToken as string | undefined)
      .filter((token): token is string => Boolean(token));

    if (tokens.length === 0) return;

    await admin.messaging().sendEachForMulticast({
      tokens,
      notification: {
        title: `${senderName} in ${groupName}`,
        body: text,
      },
      data: {
        groupId,
      },
    });
  }
);
