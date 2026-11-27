FROM mcr.microsoft.com/dotnet/sdk:10.0 AS build
WORKDIR /src

# Restore en capa separada para aprovechar la cache de Docker
COPY Foll-EmergencyAnalytics.csproj ./
RUN dotnet restore Foll-EmergencyAnalytics.csproj

COPY . .
RUN dotnet publish Foll-EmergencyAnalytics.csproj -c Release -o /app/publish --no-restore /p:UseAppHost=false

FROM mcr.microsoft.com/dotnet/aspnet:10.0 AS final
WORKDIR /app

ENV ASPNETCORE_ENVIRONMENT=Production \
    DOTNET_RUNNING_IN_CONTAINER=true \
    DOTNET_EnableDiagnostics=0

COPY --from=build /app/publish .

# Usuario no root (incluido en las imagenes oficiales de .NET)
USER app

# Program.cs escucha en http://0.0.0.0:${PORT:-8080} (Cloud Run inyecta PORT)
EXPOSE 8080
ENTRYPOINT ["dotnet", "Foll-EmergencyAnalytics.dll"]
