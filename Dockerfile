FROM eclipse-temurin:11-jdk
ADD springboot /springboot
WORKDIR /springboot
RUN chmod +x ./gradlew && ./gradlew build --no-daemon
EXPOSE 8080
ENTRYPOINT java -jar build/libs/spring-boot-FiiPractic-1.0.jar

