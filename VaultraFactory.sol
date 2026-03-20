// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title VaultraFactory — ERC-8183 Vault Deployer
/// @notice Deploy ini ke Base Sepolia via Remix
///         Setelah deploy, copy address ke vaultra-v5.html
///         Cari: const FACTORY_ADDR = '0x000...000'
///         Ganti dengan address hasil deploy ini

contract VaultraFactory {

    // ── Storage ──
    uint256 private _nextId = 1;

    struct Vault {
        uint256 id;
        address owner;
        string  name;
        uint8   assetType;   // 0=ERC20 1=ERC721 2=ERC1155 3=NATIVE
        uint8   security;    // 0=Standard 1=ZK 2=Multisig
        bytes32 proofHash;
        uint256 blockNumber;
    }

    struct ProviderStats {
        uint256 jobs;
        uint256 completedJobs;
        uint256 lastActive;
        bool    registered;
    }

    mapping(uint256 => Vault)   public vaults;
    mapping(address => uint256[]) private _ownerVaults;
    mapping(address => ProviderStats) public providers;
    address[] public providerList;

    uint256 public totalVaults;
    uint256 public totalJobs;

    // ── Events ──
    event VaultDeployed(
        uint256 indexed vaultId,
        address indexed owner,
        string  name,
        uint8   assetType,
        uint8   security,
        bytes32 proofHash
    );

    event JobCompleted(
        uint256 indexed vaultId,
        address indexed provider
    );

    event ProviderRegistered(address indexed provider);

    // ── Errors ──
    error EmptyName();
    error InvalidAsset();
    error InvalidSecurity();

    // ── Deploy Vault ──
    function deployVault(
        string calldata name,
        uint8  assetType,
        uint8  security
    ) external returns (uint256 vaultId) {
        if (bytes(name).length == 0) revert EmptyName();
        if (assetType > 3)           revert InvalidAsset();
        if (security   > 2)          revert InvalidSecurity();

        vaultId = _nextId++;

        bytes32 proof = keccak256(
            abi.encodePacked(msg.sender, vaultId, block.number)
        );

        vaults[vaultId] = Vault({
            id:          vaultId,
            owner:       msg.sender,
            name:        name,
            assetType:   assetType,
            security:    security,
            proofHash:   proof,
            blockNumber: block.number
        });

        _ownerVaults[msg.sender].push(vaultId);
        totalVaults++;
        totalJobs++;

        _registerProvider(msg.sender);
        providers[msg.sender].jobs++;
        providers[msg.sender].completedJobs++;
        providers[msg.sender].lastActive = block.timestamp;

        emit VaultDeployed(vaultId, msg.sender, name, assetType, security, proof);
        emit JobCompleted(vaultId, msg.sender);
    }

    // ── Internal ──
    function _registerProvider(address p) internal {
        if (!providers[p].registered) {
            providers[p].registered = true;
            providerList.push(p);
            emit ProviderRegistered(p);
        }
    }

    // ── Views ──
    function ownershipProof(uint256 vaultId)
        external view returns (bytes32)
    {
        return vaults[vaultId].proofHash;
    }

    function vaultsOf(address owner)
        external view returns (uint256[] memory)
    {
        return _ownerVaults[owner];
    }

    function totalProviders() external view returns (uint256) {
        return providerList.length;
    }

    function getVault(uint256 vaultId) external view returns (
        uint256 id,
        address owner,
        string memory name,
        uint8  assetType,
        uint8  security,
        bytes32 proofHash,
        uint256 blockNumber
    ) {
        Vault memory v = vaults[vaultId];
        return (v.id, v.owner, v.name, v.assetType, v.security, v.proofHash, v.blockNumber);
    }

    function getProvider(address addr) external view returns (
        uint256 jobs,
        uint256 completedJobs,
        uint256 lastActive,
        bool    registered
    ) {
        ProviderStats memory p = providers[addr];
        return (p.jobs, p.completedJobs, p.lastActive, p.registered);
    }

    function getProviders(uint256 offset, uint256 limit)
        external view returns (
            address[] memory addrs,
            uint256[] memory jobs,
            uint256[] memory completions,
            uint256[] memory lastActives
        )
    {
        uint256 total = providerList.length;
        if (offset >= total) {
            return (new address[](0), new uint256[](0), new uint256[](0), new uint256[](0));
        }
        uint256 end   = offset + limit > total ? total : offset + limit;
        uint256 count = end - offset;

        addrs       = new address[](count);
        jobs        = new uint256[](count);
        completions = new uint256[](count);
        lastActives = new uint256[](count);

        for (uint256 i = 0; i < count; i++) {
            address a  = providerList[offset + i];
            ProviderStats memory p = providers[a];
            addrs[i]       = a;
            jobs[i]        = p.jobs;
            completions[i] = p.jobs > 0 ? (p.completedJobs * 100) / p.jobs : 0;
            lastActives[i] = p.lastActive;
        }
    }
}
