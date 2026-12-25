# Local walkthrough

Deploy.run initializes the contracts. LocalDemo.run also performs the interactions below. The broadcast sender owns the initial balances and roles. Amounts use base units unless scaled by ether.

~~~solidity

        GrantToken token = new GrantToken();
        token.issue(actor, 100 ether);
        token.delegate(actor);
        token.burn(1 ether);
        VestingWallet wallet = token.vest(actor, 20 ether, 100);
        
~~~

## Interface notes

@notice The issuer creates liquid grants or deposits newly issued tokens in a linear VestingWallet. Burning restores issuance capacity. Delegation activates checkpoint voting independently of vesting.
contract GrantToken is ERC20Votes, ERC20Permit, ERC20Burnable, AccessControl {
@notice Issue circulating units within the shared supply limit.

- function issue(address to, uint256 amount) external onlyRole(ISSUER) {
@notice Lock a grant for linear release starting now. Ownership of the wallet is transferable.

- function vest(address to, uint256 amount, uint64 duration)

- function _maxSupply() internal pure override returns (uint256) {

- function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Votes) {

- function nonces(address account) public view override(ERC20Permit, Nonces) returns (uint256) {

## Reproduce measurements

Run forge snapshot to refresh .gas-snapshot. Compare numbers only with the same compiler, optimizer and test inputs. Use forge test -vvvv for per-call event and balance traces.
