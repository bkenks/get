# get

Public repository for serving files remotely with stable url references.

## Catalog

### Ubuntu Server Pre

```shell
# shortened URL
curl -fsSL https://go.ktbcloud.com/LBeNBT | sudo sh
# or long URL
curl -fsSL https://raw.githubusercontent.com/bkenks/get/refs/heads/main/scripts/sh/ubuntu-srv-pre.sh | sudo sh
```

## Running Remote Scripts

```shell
curl -fsSL <url> | sh       # Run via `sh`
curl -fsSL <url> | bash     # Run via `bash`
```

### As Sudo

```shell
curl -fsSL <url> | sudo sh
```

### Using a Commit SHA to Pin Version

```shell
curl -fsSL https://raw.githubusercontent.com/<namespace>/<repo>/<commit-sha>/<script> | sh
```

### Download -> Read -> Run

```shell
curl -fsSL <url> -o my-script.sh && less my-script.sh && sh my-script.sh
```