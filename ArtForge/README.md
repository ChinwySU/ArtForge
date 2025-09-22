# ArtForge - Algorithmic Art Generation Platform

ArtForge is a decentralized platform built on the Stacks blockchain that enables creators to mint unique NFTs using algorithmic art generation. The platform connects algorithm developers with artists, creating a marketplace for generative art creation.

## Overview

ArtForge allows users to:
- **Register Art Generators**: Developers can submit their algorithmic art generation code
- **Create Algorithmic Artworks**: Artists can use registered generators to mint unique NFTs
- **Trade Generated Art**: Standard NFT transfer functionality with royalty support
- **Earn from Algorithms**: Algorithm developers earn fees when their generators are used

## Key Features

### 🎨 Algorithmic Art Generation
- Use registered algorithms to generate unique artworks
- Each artwork is created with a unique seed ensuring originality
- Support for various art generation techniques and styles

### 💰 Creator Economy
- Algorithm developers earn fees for each use of their generators
- Artists can set royalty rates (up to 10%) for secondary sales
- Platform takes a configurable commission (default 5%)

### 🔧 Developer-Friendly
- Simple algorithm registration process
- Flexible pricing models for art generators
- Toggle generator availability as needed

### 🛡️ Secure & Decentralized
- Built on Stacks blockchain for security and transparency
- SIP-009 compliant NFT implementation
- No centralized control over artwork generation

## Smart Contract Functions

### For Algorithm Developers

#### `register-art-generator`
Register a new art generation algorithm on the platform.
```clarity
(register-art-generator 
    "fractal-trees-v1"     ;; Unique generator identifier
    "Fractal Tree Generator" ;; Display name
    "Creates beautiful fractal tree patterns" ;; Description
    u1000000)              ;; Usage cost in microSTX
```

#### `toggle-generator-availability`
Enable or disable registered algorithm.
```clarity
(toggle-generator-availability "fractal-trees-v1")
```

### For Artists

#### `create-algorithmic-artwork`
Generate and mint a new NFT using a registered algorithm.
```clarity
(create-algorithmic-artwork 
    "fractal-trees-v1"     ;; Generator to use
    u12345                 ;; Random seed for uniqueness
    "https://..."          ;; Metadata URI
    u250)                  ;; Royalty rate (2.5%)
```

#### `transfer-artwork`
Transfer artwork to another user.
```clarity
(transfer-artwork u1 tx-sender 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### Read-Only Functions

- `get-artwork-details(artwork-id)` - Get complete artwork information
- `get-art-generator(generator-key)` - Get algorithm details
- `get-creator-artwork-count(creator)` - Get user's artwork count
- `get-generator-usage-stats(generator-key)` - Get algorithm usage statistics
- `get-platform-overview()` - Get platform-wide statistics

## Getting Started

### Prerequisites
- Stacks wallet (Hiro Wallet, Xverse, etc.)
- STX tokens for transaction fees and generator usage
- Basic understanding of Clarity smart contracts

### Deploying the Contract

1. Clone this repository
2. Deploy using Clarinet or preferred deployment method:
```bash
clarinet deploy --mainnet artforge
```

### Using ArtForge

1. **As an Algorithm Developer**:
   - Create your art generation algorithm
   - Register it on ArtForge with pricing
   - Earn STX when artists use your generator

2. **As an Artist**:
   - Browse available art generators
   - Select a generator and provide a unique seed
   - Mint your algorithmic artwork as an NFT
   - Set royalty rates for future sales

## Technical Details

### NFT Standard Compliance
ArtForge implements the SIP-009 NFT standard, ensuring compatibility with all Stacks NFT marketplaces and wallets.

### Data Storage
- **On-chain**: Algorithm registry, artwork metadata, ownership
- **Off-chain**: Actual artwork files (referenced by URI)

### Fee Structure
- **Platform Commission**: 5% (configurable by admin, max 20%)
- **Creator Royalties**: Up to 10% (set per artwork)
- **Algorithm Usage**: Set by algorithm developer

## Security Considerations

- Contract owner privileges are limited to fee adjustment and emergency functions
- Algorithm developers can only control their own generators
- Maximum royalty rates are enforced (10%)
- Collection size limits prevent spam

## Roadmap

- [ ] Batch minting functionality
- [ ] Algorithm rating and review system
- [ ] Advanced royalty splitting
- [ ] Integration with decentralized storage (IPFS)
- [ ] Mobile-friendly web interface

## Contributing

Contributions are welcome! 