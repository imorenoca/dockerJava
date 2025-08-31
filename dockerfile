# Imagen base con Maven + JDK 17
# Imagen base con Maven y JDK 21
FROM maven:3.9.4-eclipse-temurin-21

# Directorio de trabajo
WORKDIR /app

# Copiar solo pom.xml primero para cachear dependencias
COPY pom.xml .

# Descargar dependencias de Maven offline
RUN mvn dependency:go-offline

# Copiar código fuente
COPY src ./src

# Actualizar sistema y paquetes
RUN apt-get update && \
    apt-get upgrade -y && \
    apt-get install -y --no-install-recommends bash curl wget gnupg && \
    rm -rf /var/lib/apt/lists/*

# Instalar Trivy vía repositorio oficial
RUN apt-get update && \
    apt-get install -y --no-install-recommends wget gnupg lsb-release && \
    wget -qO - https://aquasecurity.github.io/trivy-repo/deb/public.key | apt-key add - && \
    echo "deb https://aquasecurity.github.io/trivy-repo/deb $(lsb_release -sc) main" | tee /etc/apt/sources.list.d/trivy.list && \
    apt-get update && \
    apt-get install -y trivy && \
    rm -rf /var/lib/apt/lists/*

# Arrancar la aplicación con DevTools
CMD mvn clean spring-boot:run

