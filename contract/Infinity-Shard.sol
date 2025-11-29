// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";
import "@openzeppelin/contracts/utils/Counters.sol";

/**
 * @title Infinity Shard
 * @dev Soulbound NFT (non-transferable) that evolves with its owner.
 *      Users can "feed" their shard with experience points to level it up.
 */
contract InfinityShard is ERC721, ERC721URIStorage, Ownable {
    using Counters for Counters.Counter;
    
    Counters.Counter private _tokenIds;

    struct ShardData {
        uint256 level;
        uint256 experience;
        uint256 lastUpdated;
        string essence; // e.g., "Warrior", "Sage", "Creator"
    }

    mapping(uint256 => ShardData) public shards;

    // Experience needed to reach next level: level * 1000
    uint256 public constant EXP_PER_LEVEL = 1000;

    event ShardMinted(address indexed owner, uint256 indexed tokenId, string essence);
    event ExperienceGained(uint256 indexed tokenId, uint256 amount, uint256 newLevel);
    event EssenceEvolved(uint256 indexed tokenId, string newEssence);

    constructor() ERC721("Infinity Shard", "ISHD") Ownable(msg.sender) {}

    /**
     * @dev Mint a new soulbound Infinity Shard (only once per address)
     */
    function mintShard(string memory initialEssence) external {
        require(balanceOf(msg.sender) == 0, "You already own an Infinity Shard");

        _tokenIds.increment();
        uint256 newId = _tokenIds.current();

        _safeMint(msg.sender, newId);
        _setTokenURI(newId, "ipfs://Qm.../metadata.json"); // placeholder

        shards[newId] = ShardData({
            level: 1,
            experience: 0,
            lastUpdated: block.timestamp,
            essence: initialEssence
        });

        emit ShardMinted(msg.sender, newId, initialEssence);
    }

    /**
     * @dev Add experience to your own shard. Anyone can feed it (gamification).
     */
    function gainExperience(uint256 tokenId, uint256 amount) external {
        require(ownerOf(tokenId) != address(0), "Token does not exist");
        require(amount > 0, "Amount must be > 0");

        ShardData storage shard = shards[tokenId];
        uint256 oldLevel = shard.level;

        shard.experience += amount;
        shard.lastUpdated = block.timestamp;

        // Level up logic
        uint256 newLevel = shard.experience / EXP_PER_LEVEL + 1;
        if (newLevel > oldLevel) {
            shard.level = newLevel;
        }

        emit ExperienceGained(tokenId, amount, shard.level);
    }

    /**
     * @dev Owner can evolve the essence of their shard (rare event)
     */
    function evolveEssence(uint256 tokenId, string memory newEssence) external {
        require(ownerOf(tokenId) == msg.sender, "Not the shard owner");
        require(shards[tokenId].level >= 10, "Shard must be at least level 10 to evolve");

        shards[tokenId].essence = newEssence;
        emit EssenceEvolved(tokenId, newEssence);
    }

    // Soulbound: disable all transfers
    function _beforeTokenTransfer(
        address from,
        address to,
        uint256 firstTokenId,
        uint256 batchSize
    ) internal override(ERC721) {
        require(from == address(0), "Infinity Shard is soulbound - cannot be transferred");
        super._beforeTokenTransfer(from, to, firstTokenId, batchSize);
    }

    // Required overrides
    function _burn(uint256 tokenId) internal override(ERC721, ERC721URIStorage) {
        super._burn(tokenId);
    }

    function tokenURI(uint256 tokenId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (string memory)
    {
        return super.tokenURI(tokenId);
    }

    function supportsInterface(bytes4 interfaceId)
        public
        view
        override(ERC721, ERC721URIStorage)
        returns (bool)
    {
        return super.supportsInterface(interfaceId);
    }
}
