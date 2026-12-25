# GrantToken

The issuer creates liquid grants or deposits newly issued tokens in a linear VestingWallet. Burning restores issuance capacity. Delegation activates checkpoint voting independently of vesting.

**Unaudited educational build. Use a disposable Anvil chain only.**

## Run locally

Use Bash with Git, Make and Foundry. The CI target is Foundry 1.11.0 and solc 0.8.39. Run these commands from the directory containing this README.

```sh
make deps
make check
make demo
forge test --gas-report
forge coverage
```

Run `anvil` in a second terminal on its default port. Use `make local` to send the demonstration transactions from its first unlocked account. The demo creates a fresh deployment on each run. Never point it at a public endpoint.

## Architecture

```mermaid
flowchart LR
  User --> GrantToken
  GrantToken --> Accounting["Supply cap"]
  Accounting --> Result["Vested votes"]
```

A grant of 20 units over 100 seconds releases 10 at second 50. Only tokens held by a delegating account contribute votes.

## Verification

The workflow test executes the scripted scenario and checks resulting balances or state transitions. The fuzz suite runs 1,000 cases. The invariant suite checks the following property after randomized calls.

```solidity
token.totalSupply()<=token.CAP()
```

See [the walkthrough](docs/GUIDE.md) for call order and the generated interface reference. [Review trust assumptions](SECURITY.md) before adapting any contract.
