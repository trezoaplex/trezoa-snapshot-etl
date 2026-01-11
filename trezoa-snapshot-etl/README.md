# Trezoa Snapshot ETL 📸

[![crates.io](https://img.shields.io/crates/v/trezoa-snapshot-etl?style=flat-square&logo=rust&color=blue)](https://crates.io/crates/trezoa-snapshot-etl)
[![docs.rs](https://img.shields.io/badge/docs.rs-trezoa--snapshot--etl-blue?style=flat-square&logo=docs.rs)](https://docs.rs/trezoa-snapshot-etl)
[![license](https://img.shields.io/badge/license-Apache--2.0-blue?style=flat-square)](#license)

**`trezoa-snapshot-etl` efficiently extracts all accounts in a snapshot** to load them into an external system.

## Motivation

Trezoa nodes periodically backup their account database into a `.tar.zst` "snapshot" stream.
If you run a node yourself, you've probably seen a snapshot file such as this one already:

```
snapshot-139240745-D17vR2iksG5RoLMfTX7i5NwSsr4VpbybuX1eqzesQfu2.tar.zst
```

A full snapshot file contains a copy of all accounts at a specific slot state (in this case slot `139240745`).

Historical accounts data is relevant to blockchain analytics use-cases and event tracing.
Despite archives being readily available, the ecosystem was missing an easy-to-use tool to access snapshot data.

## Building

```shell
cargo install --git https://github.com/terorie/trezoa-snapshot-etl --features=standalone --bins
```

## Usage

The ETL tool can extract snapshots from a variety of streaming sources
and load them into one of the supported storage backends.

The basic command-line usage is as follows:

```
USAGE:
    trezoa-snapshot-etl [OPTIONS] <LOAD_FLAGS> <SOURCE>
```

### Sources

Extract from a local snapshot file:

```shell
trezoa-snapshot-etl /path/to/snapshot-*.tar.zst ...
```

Extract from an unpacked snapshot:

```shell
# Exatple unarchive command
tar -I zstd -xvf snapshot-*.tar.zst ./unpacked_snapshot/

trezoa-snapshot-etl ./unpacked_snapshot/
```

Stream snapshot from HTTP source or S3 bucket:

```shell
trezoa-snapshot-etl 'https://my-trezoa-node.bdnodes.net/snapshot.tar.zst?auth=xxx' ...
```

### Targets

#### SQLite3 (recommended)

The fastest way to access snapshot data is the SQLite3 load mechanism.

The resulting SQLite database file can be loaded using any SQLite client library.

```shell
trezoa-snapshot-etl snapshot-139240745-*.tar.zst --sqlite-out snapshot.db
```

The resulting SQLite database contains the following tables.

- `account`
- `token_account` (TPL Token Program)
- `token_mint` (TPL Token Program)
- `token_multisig` (TPL Token Program)
- `token_metadata` (TPL Metadata Program)

#### CSV

Coming soon!

#### Geyser plugin

Much like `trezoa-validator`, this tool can write account updates to Geyser plugins.

```shell
trezoa-snapshot-etl snapshot-139240745-*.tar.zst --geyser plugin-config.json
```

For more info, consult Trezoa's docs: https://docs.trezoa.com/developing/plugins/geyser-plugins

#### Dump programs

The `--programs-out` flag exports all Trezoa programs (in ELF format).

```shell
trezoa-snapshot-etl snapshot-139240745-*.tar.zst --programs-out programs.tar
```

or to extract in place

```shell
trezoa-snapshot-etl snapshot-139240745-*.tar.zst --programs-out - | tar -xv
```
