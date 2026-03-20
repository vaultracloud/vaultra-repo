// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title IERC8183 — Vaultra Ownership Standard Interface
/// @notice Cryptographic digital ownership standard for the EVM
/// @dev All functions are view or mutating with strict proof regeneration
interface IERC8183 {

    /// @notice Emitted when a new vault is created
    event VaultSealed(
        uint256 indexed vaultId,
        address indexed owner,
        bytes32 proofHash,
        uint256 blockNumber
    );

    /// @notice Emitted when vault ownership is transferred
    event CustodyTransferred(
        uint256 indexed vaultId,
        address indexed from,
        address indexed to,
        bytes32 newProof
    );

    /// @notice Returns the cryptographic ownership proof for a vault
    /// @param vaultId The vault identifier
    /// @return bytes32 keccak256 proof binding owner + vault + block
    function ownershipProof(uint256 vaultId) external view returns (bytes32);

    /// @notice Returns the owner of a vault
    function ownerOf(uint256 vaultId) external view returns (address);

    /// @notice Secure transfer requiring dual EIP-712 signatures
    /// @param to          Recipient address
    /// @param vaultId     Vault to transfer
    /// @param senderSig   Signature from current owner
    /// @param receiverSig Signature from recipient
    function secureTransfer(
        address to,
        uint256 vaultId,
        bytes calldata senderSig,
        bytes calldata receiverSig
    ) external;

    /// @notice Verify ownership using a zero-knowledge proof
    /// @param vaultId Vault to verify
    /// @param zkProof ZK proof (Groth16 or PLONK)
    function verifyOwnership(
        uint256 vaultId,
        bytes32 zkProof
    ) external view returns (bool);
}
