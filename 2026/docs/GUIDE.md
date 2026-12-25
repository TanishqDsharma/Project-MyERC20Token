# Roles and checkpoints

The deployer receives DEFAULT_ADMIN_ROLE and ISSUER. Use grantRole to appoint another issuer. Revoke the deployment account after transferring administration. The cap applies to both wallet balances and liquid balances. It limits live supply, so a burn permits fresh issuance.

Delegate before taking a governance snapshot. Permit changes allowance through a signed approval and a nonce. It does not activate voting. A wallet releases ERC-20 funds by token address. Release can be triggered by anyone and pays the current wallet owner.

## Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        GrantToken token = new GrantToken();
        token.issue(actor, 100 ether);
        token.delegate(actor);
        token.burn(1 ether);
        VestingWallet wallet = token.vest(actor, 20 ether, 100);

~~~

## Contract reference

### `issue`

Issue circulating units within the shared supply limit.

~~~solidity
function issue(address to, uint256 amount) external onlyRole(ISSUER)
~~~

### `vest`

Lock a grant for linear release starting now. Ownership of the wallet is transferable.

~~~solidity
function vest(address to, uint256 amount, uint64 duration)
        external
        onlyRole(ISSUER)
        returns (VestingWallet wallet)
~~~

## Reproduce verification

Use `forge test --match-contract Boundaries -vvvv` for edge cases and `forge test --match-contract Suite` for the complete workflow, fuzz cases and invariants. Run `forge coverage` and inspect the row for `src/GrantToken.sol`. The combined total also includes dependency code. A passing invariant only checks the property written in the test over the generated calls.

Local verification used Forge 1.3.5 and Solidity 0.8.30 with the Cancun EVM and 200 optimizer runs. The configuration targets Solidity 0.8.39. Regenerate gas measurements with `forge snapshot` when changing the compiler.

## Continuous integration configuration

The following workflow is provided for review. It is inactive until installed at `.github/workflows/portfolio.yml` in the repository root.

~~~yaml
name: Portfolio checks
on: [push, pull_request]
permissions:
  contents: read
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
        with:
          submodules: false
      - uses: foundry-rs/foundry-toolchain@v1
        with:
          version: v1.11.0
      - run: |
          if [ -d 2026 ]; then cd 2026; fi
          make deps check demo
          forge test --gas-report
          forge coverage
~~~
