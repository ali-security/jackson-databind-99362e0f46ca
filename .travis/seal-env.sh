# Sourced from .travis.yml before_install and from .github/workflows/seal-build.yml.
# Travis no longer provisions openjdk7, so the SEAL_JDK=7 leg installs Zulu 7.
# Maven 3.9.x (the image default) cannot run on JDK 7, so every leg uses Maven 3.8.8.

if [ "${SEAL_JDK:-}" = "7" ]; then
  BASE_JAVA_HOME="${JAVA_HOME}"
  mkdir -p /tmp/zulu-jdk
  curl -fsSL --retry 5 -o /tmp/zulu7.tar.gz \
    https://cdn.azul.com/zulu/bin/zulu7.56.0.11-ca-jdk7.0.352-linux_x64.tar.gz
  tar -xzf /tmp/zulu7.tar.gz -C /tmp/zulu-jdk --strip-components=1
  # JDK 7's truststore is too old for today's Maven Central chain: reuse the base JDK 8 one.
  BASE_CACERTS="$(find -L "${BASE_JAVA_HOME}" -name cacerts | head -n 1)"
  ZULU_CACERTS="$(find -L /tmp/zulu-jdk -name cacerts | head -n 1)"
  if [ -n "${BASE_CACERTS}" ] && [ -n "${ZULU_CACERTS}" ]; then
    cp -f "${BASE_CACERTS}" "${ZULU_CACERTS}"
  fi
  export JAVA_HOME=/tmp/zulu-jdk
  export PATH="${JAVA_HOME}/bin:${PATH}"
  export MAVEN_OPTS="-Dhttps.protocols=TLSv1.2 -XX:MaxPermSize=512m"
fi

SEAL_MVN_VERSION=3.8.8
if [ ! -x "/tmp/apache-maven-${SEAL_MVN_VERSION}/bin/mvn" ]; then
  curl -fsSL --retry 5 -o /tmp/maven.tar.gz \
    "https://archive.apache.org/dist/maven/maven-3/${SEAL_MVN_VERSION}/binaries/apache-maven-${SEAL_MVN_VERSION}-bin.tar.gz" \
  || curl -fsSL --retry 5 -o /tmp/maven.tar.gz \
    "https://dlcdn.apache.org/maven/maven-3/${SEAL_MVN_VERSION}/binaries/apache-maven-${SEAL_MVN_VERSION}-bin.tar.gz"
  tar -xzf /tmp/maven.tar.gz -C /tmp
fi
export M2_HOME="/tmp/apache-maven-${SEAL_MVN_VERSION}"
export PATH="${M2_HOME}/bin:${PATH}"
java -version
mvn -version
