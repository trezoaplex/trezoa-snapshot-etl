FROM rust:1.70.0

RUN apt-get update && apt install -y git curl

WORKDIR /app

# Clone geyser repo
RUN git clone --depth 1 --branch v0.1.11 https://github.com/extrnode/trezoa-geyser-zmq

COPY ./trezoa-snapshot-etl trezoa-snapshot-etl
COPY Cargo.* ./

# build geyser zmq
RUN cargo build --release -p trezoa-geyser-plugin-scaffold

# build snapshot etl
RUN cargo build --features=standalone --bin=trezoa-snapshot-etl

ENTRYPOINT ["cargo", "r", "--features=standalone", "--bin=trezoa-snapshot-etl"]