// SPDX-License-Identifier: MIT
pragma solidity ^0.8.30;

import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Votes.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/access/AccessControl.sol";
import "@openzeppelin/contracts/finance/VestingWallet.sol";
/// @notice The issuer creates liquid grants or deposits newly issued tokens in a linear VestingWallet. Burning restores issuance capacity. Delegation activates checkpoint voting independently of vesting.

contract GrantToken is ERC20Votes, ERC20Permit, ERC20Burnable, AccessControl {
    bytes32 public constant ISSUER = keccak256("ISSUER");
    uint256 public constant CAP = 1_000_000 ether;

    event Grant(address indexed beneficiary, address wallet, uint256 amount);

    constructor() ERC20("Grant", "GRT") ERC20Permit("Grant") {
        _grantRole(DEFAULT_ADMIN_ROLE, msg.sender);
        _grantRole(ISSUER, msg.sender);
    }
    /// @notice Issue circulating units within the shared supply limit.

    function issue(address to, uint256 amount) external onlyRole(ISSUER) {
        _mint(to, amount);
    }
    /// @notice Lock a grant for linear release starting now. Ownership of the wallet is transferable.

    function vest(address to, uint256 amount, uint64 duration)
        external
        onlyRole(ISSUER)
        returns (VestingWallet wallet)
    {
        require(duration > 0 && amount > 0);
        wallet = new VestingWallet(to, uint64(block.timestamp), duration);
        _mint(address(wallet), amount);
        emit Grant(to, address(wallet), amount);
    }

    function _maxSupply() internal pure override returns (uint256) {
        return CAP;
    }

    function _update(address from, address to, uint256 value) internal override(ERC20, ERC20Votes) {
        super._update(from, to, value);
    }

    function nonces(address account) public view override(ERC20Permit, Nonces) returns (uint256) {
        return super.nonces(account);
    }
}
