# Runs AI Test Generator without a local Java or Chromium install.
# The official Playwright image already contains Node.js and the browsers.
FROM mcr.microsoft.com/playwright:v1.60.0-noble

# Java is required by Allure to build the test report.
RUN apt-get update \
    && apt-get install -y --no-install-recommends default-jre-headless \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY tsconfig.json playwright.config.ts ./
COPY src ./src

# No browser can be opened inside a container, so write a static Allure report
# to ./allure-report instead of starting "allure serve".
ENV SERVE_REPORT=false

# Generated specs, raw results and the HTML report land in these folders.
# Mount them to keep the files on your machine.
VOLUME ["/app/output", "/app/allure-results", "/app/allure-report"]

ENTRYPOINT ["npm", "start", "--silent", "--"]
