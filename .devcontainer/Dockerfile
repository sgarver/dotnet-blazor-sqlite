FROM mcr.microsoft.com/dotnet/sdk:10.0

RUN apt-get update && apt-get install -y \
    git \
    sqlite3 \
    curl \
    wget \
    unzip \
    vim \
    bash-completion \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /workspace

ENV ASPNETCORE_ENVIRONMENT=Development
