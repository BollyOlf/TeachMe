npx cap add android
npx capacitor-assets generate --android --iconBackgroundColor '#1A73C8' --splashBackgroundColor '#1A73C8'
ionic build
npx cap sync android
cd android && ./gradlew assembleDebug
