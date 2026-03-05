importScripts(
  "https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js",
);
importScripts(
  "https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js",
);

firebase.initializeApp({
  // Project Settings -> General -> Your apps -> Select Web App -> SDK Setup and Configuration
  // TODO: The user usually needs to paste their config here, but for now we'll leave placeholders
  // or rely on automatic configuration if hosted on Firebase Hosting.
  // However, for local dev without hosting, explicit config is often needed in the SW
  // OR the SW just handles background messages if the main app initialized it.

  // Actually, for flutterfire, we often don't need to hardcode config in SW if we just want background handling
  // but standard practice is to initialize.
  // Since I don't have the user's config, I will add a comment.
  apiKey: "AIzaSyCfGWJP7Y-zTIcPNaHmMO6CPS1GFz0R1Uo",
  authDomain: "notify-demo-3be73.firebaseapp.com",
  projectId: "notify-demo-3be73",
  storageBucket: "notify-demo-3be73.firebasestorage.app",
  messagingSenderId: "142312136181",
  appId: "1:142312136181:web:5ae90f6963f0676a0394bc",
});

const messaging = firebase.messaging();

messaging.onBackgroundMessage((payload) => {
  console.log(
    "[firebase-messaging-sw.js] Received background message ",
    payload,
  );
  // Customize notification here
  const notificationTitle = payload.notification.title;
  const notificationOptions = {
    body: payload.notification.body,
    icon: "/icons/Icon-192.png",
  };

  self.registration.showNotification(notificationTitle, notificationOptions);
});
