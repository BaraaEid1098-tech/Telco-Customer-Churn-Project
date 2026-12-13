FROM mcr.microsoft.com/dotnet/sdk:9.0 AS build
WORKDIR /src

COPY ["BackEnd/Directory.Build.props", "BackEnd/"]
COPY ["BackEnd/Churn.API/Churn.API.csproj", "BackEnd/Churn.API/"]
COPY ["BackEnd/Churn.Application/Churn.Application.csproj", "BackEnd/Churn.Application/"]
COPY ["BackEnd/Churn.Domain/Churn.Domain.csproj", "BackEnd/Churn.Domain/"]
COPY ["BackEnd/Churn.Infrastructure/Churn.Infrastructure.csproj", "BackEnd/Churn.Infrastructure/"]
RUN dotnet restore "BackEnd/Churn.API/Churn.API.csproj"

COPY BackEnd/ BackEnd/
WORKDIR /src/BackEnd
RUN dotnet publish "Churn.API/Churn.API.csproj" \
	-c Release \
	-o /app/publish \
	--no-restore

ARG RAILWAY_LOCAL_SQL=false
COPY UI/ /retenscope-ui/
RUN if [ "$RAILWAY_LOCAL_SQL" = "true" ]; then \
	mkdir -p /app/publish/wwwroot && \
	cp -r /retenscope-ui/. /app/publish/wwwroot/ && \
	sed -i "s|^const DEFAULT_API_URL = .*;|const DEFAULT_API_URL = window.location.origin;|" /app/publish/wwwroot/app.js && \
	curl -fsSL --retry 3 -o /tmp/chisel.gz https://github.com/jpillora/chisel/releases/download/v1.12.0/chisel_1.12.0_linux_amd64.gz && \
	printf '%s\n' 'f3f180f1d93aa72cce4e6386f98cc06569a0146fbd65eb4423cf83e6434bcfe6  /tmp/chisel.gz' | sha256sum -c - && \
	gzip -dc /tmp/chisel.gz > /app/publish/chisel && \
	chmod 0755 /app/publish/chisel; \
	fi

FROM mcr.microsoft.com/dotnet/aspnet:9.0 AS runtime
WORKDIR /app
COPY --from=build /app/publish .
COPY BackEnd/start-api.sh .

EXPOSE 8080
ENTRYPOINT ["/bin/bash", "/app/start-api.sh"]
