# Stage 1: Build Flutter Web app
FROM ubuntu:22.04 AS builder

# Install dependencies
RUN apt-get update && apt-get install -y \
    curl git unzip xz-utils zip libglu1-mesa openjdk-17-jdk \
    && rm -rf /var/lib/apt/lists/*

# Install Flutter 3.13.6 (matches Dart 3.1+)
RUN git clone https://github.com/flutter/flutter.git -b stable --depth 1 /flutter

ENV PATH="/flutter/bin:/flutter/bin/cache/dart-sdk/bin:${PATH}"
ENV PUB_CACHE="/root/.pub-cache"

WORKDIR /app

# Copy pubspec files first for caching
COPY pubspec.* ./
RUN flutter pub get

# Copy all project files
COPY . .

# Build the web app
RUN flutter build web --release

# Stage 2: Serve with nginx
FROM nginx:stable-alpine

# Copy built Flutter web app
COPY --from=builder /app/build/web /usr/share/nginx/html

# Optional: Add nginx config for SPA routing
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
