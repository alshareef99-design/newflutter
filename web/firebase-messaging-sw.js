// Firebase Cloud Messaging Service Worker
// This file is required for FCM to work on Web

importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-app-compat.js');
importScripts('https://www.gstatic.com/firebasejs/9.22.0/firebase-messaging-compat.js');

// Initialize Firebase in the service worker
// Configuration from firebase_options.dart
firebase.initializeApp({
  apiKey: "AIzaSyAFzV5CAZFruILCzWsRwTY8DV7AyAQmd0Y",
  authDomain: "lsc-flutter.firebaseapp.com",
  databaseURL: "https://lsc-flutter-default-rtdb.firebaseio.com",
  projectId: "lsc-flutter",
  storageBucket: "lsc-flutter.firebasestorage.app",
  messagingSenderId: "317481845633",
  appId: "1:317481845633:web:b7a352c4d4626abf625e80",
  measurementId: "G-J0GB8CG92M"
});

// Retrieve an instance of Firebase Messaging so that it can handle background messages
const messaging = firebase.messaging();

// Handle background messages
messaging.onBackgroundMessage((payload) => {
  console.log('[FCM Service Worker] Background message received');
  
  // Check if this is a data-only message (no notification field)
  if (!payload.notification && payload.data) {
    console.log('[FCM] Data-only message - will be handled by foreground listener');
    console.log('[FCM] Type:', payload.data.type, 'Transaction:', payload.data.transaction_id);
    // For data-only messages, we don't show a notification
    // The foreground listener in Flutter will handle it
    return;
  }
  
  // If there is a notification field, show it
  const notificationTitle = payload.notification?.title || 'New Notification';
  const notificationOptions = {
    body: payload.notification?.body || 'You have a new notification',
    icon: payload.notification?.icon || '/icons/Icon-192.png',
    badge: '/icons/Icon-192.png',
    data: payload.data
  };

  console.log('[FCM] Showing notification:', notificationTitle);
  return self.registration.showNotification(notificationTitle, notificationOptions);
});

// Handle notification click
self.addEventListener('notificationclick', (event) => {
  console.log('[firebase-messaging-sw.js] Notification click received.');
  
  event.notification.close();
  
  // Open the app
  event.waitUntil(
    clients.openWindow('/')
  );
});
