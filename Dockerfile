# Stage 1: Base image with Java and essential tools
FROM eclipse-temurin:17-jdk-focal as base

# Install required packages
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    wget \
    unzip \
    git \
    && apt-get clean

# Set up environment variables for the Android SDK
ENV ANDROID_SDK_VERSION=11076708
ENV ANDROID_SDK_ROOT=/opt/android-sdk
ENV PATH=$PATH:$ANDROID_SDK_ROOT/cmdline-tools/latest/bin:$ANDROID_SDK_ROOT/platform-tools

# Download and install the Android SDK command-line tools
RUN mkdir -p $ANDROID_SDK_ROOT && \
    wget -q https://dl.google.com/android/repository/commandlinetools-linux-${ANDROID_SDK_VERSION}_latest.zip -O /tmp/sdk.zip && \
    unzip /tmp/sdk.zip -d $ANDROID_SDK_ROOT && \
    rm /tmp/sdk.zip && \
    mv $ANDROID_SDK_ROOT/cmdline-tools $ANDROID_SDK_ROOT/latest && \
    mkdir -p $ANDROID_SDK_ROOT/cmdline-tools && \
    mv $ANDROID_SDK_ROOT/latest $ANDROID_SDK_ROOT/cmdline-tools/

# Accept SDK licenses and install required platforms and tools
RUN yes | $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager --licenses && \
    $ANDROID_SDK_ROOT/cmdline-tools/latest/bin/sdkmanager "platforms;android-34" "build-tools;34.0.0" "platform-tools"

# Stage 2: Build the application
FROM base as builder

# Set the working directory
WORKDIR /app

# Copy the application source code
COPY . .

# Grant execution permissions to the Gradle wrapper
RUN chmod +x ./gradlew

# Run the build
CMD ["./gradlew", "build"]
