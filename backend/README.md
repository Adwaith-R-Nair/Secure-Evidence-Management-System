# Backend - (Foundry)

Smart contracts and tests for the Secure Evidence Management System.

## Layout

- `src/`: Solidity contracts
- `test/`: Forge tests
- `script/`: deployment and operational scripts
- `lib/`: local dependencies (ignored from git)

## Prerequisites

- Install Foundry: https://book.getfoundry.sh/getting-started/installation
- Run `foundryup` after install

## Setup

```bash
cd backend
forge install foundry-rs/forge-std --no-commit
```

The repository intentionally ignores `lib/` so dependencies are reproducible locally/CI and not vendored into git history.

## Commands

```bash
forge build
forge test -vvv
forge fmt
forge snapshot
```

## Local chain and scripts

```bash
anvil
forge script script/Counter.s.sol:CounterScript --rpc-url <RPC_URL> --private-key <PRIVATE_KEY> --broadcast
```

## Environment

Create a local `.env` (ignored by git) for secrets such as RPC URLs and deployer keys.
