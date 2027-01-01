FROM eclipse-temurin:21-jdk AS builder

WORKDIR /app

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
       curl wget unzip ca-certificates \
    && rm -rf /var/lib/apt/lists/*

COPY .mvn ./.mvn
COPY mvnw pom.xml ./
COPY src ./src

RUN chmod +x mvnw

RUN java -version && ./mvnw --version

RUN ./mvnw -B clean package -DskipTests

RUN WAR_FILE="$(find target -maxdepth 1 -name '*.war' -print -quit)" \
    && test -n "$WAR_FILE" \
    && cp "$WAR_FILE" /tmp/jpetstore.war

FROM tomcat:9.0-jdk21-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=builder /tmp/jpetstore.war \
    /usr/local/tomcat/webapps/jpetstore.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
