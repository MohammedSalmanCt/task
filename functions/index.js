const functions = require("firebase-functions");
const admin = require("firebase-admin");

admin.initializeApp();

exports.sendOrderNotification = functions.firestore
  .document("orders/{orderId}")
  .onCreate(async (snapshot, context) => {

    const orderData = snapshot.data();
    const userId = orderData.userId;

    const userDoc = await admin.firestore()
      .collection("users")
      .doc(userId)
      .get();

    const token = userDoc.data().fcmToken;

    if (!token) return null;

    const payload = {
      notification: {
        title: "Order Successful 🎉",
        body: "Tap to view your order"
      },
      data: {
        documentId: context.params.orderId
      }
    };

    return admin.messaging().sendToDevice(token, payload);
  });
