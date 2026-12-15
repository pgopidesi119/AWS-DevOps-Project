FROM reactnativecommunity/react-native-android:v13.2.1 AS builder

WORKDIR /reactnativesrc/
COPY package*.json ./
RUN npm ci
COPY . .
WORKDIR android/
RUN chmod +x gradlew
RUN ./gradlew assembleRelease

FROM scratch AS runner
COPY --from=builder /reactnativesrc/android/app/build/outputs/apk/release/app-release.apk /reactnativeapp.apk
ENTRYPOINT ["/reactnativeapp.apk"]
