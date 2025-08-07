FROM --platform=$BUILDPLATFORM mcr.microsoft.com/dotnet/sdk:8.0  AS build
ARG TARGETARCH
WORKDIR /source

COPY ["*.sln", "./"]
COPY ["App.csproj", "/"]
COPY ["appsettings.json", "appsettings/"]

RUN apt-get update && \
    apt-get install -y ca-certificates && \
    rm -rf /var/lib/apt/lists/*


#ENV DOTNET_NUGET_SIGNATURE_VERIFICATION=false


#RUN dotnet restore -a $TARGETARCH --disable-parallel

COPY . .
WORKDIR /source

RUN dotnet publish -c Release -a $TARGETARCH  --self-contained false -o /app --disable-parallel

FROM  mcr.microsoft.com/dotnet/aspnet:8.0 AS final
WORKDIR /app

COPY --from=build /app ./

HEALTHCHECK --interval=5m --timeout=5s --start-period=10s --retries=3 CMD curl --fail http://localhost:80/health || exit 1
ENTRYPOINT ["dotnet", "App.dll"]