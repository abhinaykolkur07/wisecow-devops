FROM ubuntu:24.04

RUN apt-get update \
 && apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd \
 && rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

WORKDIR /app
COPY --chmod=755 wisecow.sh .

USER 10001
EXPOSE 4499
CMD ["./wisecow.sh"]
