#
#    Copyright 2010-2026 the original author or authors.
#
#    Licensed under the Apache License, Version 2.0 (the "License");
#    you may not use this file except in compliance with the License.
#    You may obtain a copy of the License at
#
#       https://www.apache.org/licenses/LICENSE-2.0
#
#    Unless required by applicable law or agreed to in writing, software
#    distributed under the License is distributed on an "AS IS" BASIS,
#    WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
#    See the License for the specific language governing permissions and
#    limitations under the License.
#

#FROM openjdk:25
#COPY . /usr/src/myapp
#WORKDIR /usr/src/myapp
#RUN ./mvnw clean package
#CMD ./mvnw cargo:run -P tomcat9

FROM maven:3.9-eclipse-temurin-17 AS builder

WORKDIR /app

COPY pom.xml .
COPY src ./src

RUN mvn -B clean package

RUN WAR_FILE="$(find target -maxdepth 1 -name '*.war' -print -quit)" \
    && test -n "$WAR_FILE" \
    && cp "$WAR_FILE" /tmp/jpetstore.war

FROM tomcat:9.0-jdk17-temurin

RUN rm -rf /usr/local/tomcat/webapps/*

COPY --from=builder /tmp/jpetstore.war \
    /usr/local/tomcat/webapps/jpetstore.war

EXPOSE 8080

CMD ["catalina.sh", "run"]
