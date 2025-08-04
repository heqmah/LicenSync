# LicenSync

**Tokenize Music Track Ownership and Performance Rights as NFTs**

LicenSync is a blockchain-based smart contract system built on the Stacks blockchain that revolutionizes music rights management by tokenizing track ownership and performance rights as Non-Fungible Tokens (NFTs). This enables transparent, automated, and decentralized management of music licensing, royalty distribution, and broadcast rights.

## Overview

LicenSync addresses key challenges in the music industry:

- **Fragmented Rights Management**: Traditional music rights are managed through multiple intermediaries
- **Opaque Royalty Distribution**: Artists often lack transparency in how royalties are calculated and distributed
- **Complex Licensing Process**: Obtaining broadcast or performance licenses involves lengthy negotiations
- **Proof of Ownership**: Establishing clear ownership and authenticity of musical works

By leveraging blockchain technology, LicenSync creates a transparent, immutable record of music ownership and automates licensing transactions through smart contracts.

## Features

### 🎵 Track Registration & NFT Minting
- Register new music tracks with comprehensive metadata
- Mint unique NFTs representing track ownership
- Store audio fingerprints for authenticity verification
- Immutable recording date and composer information

### 💰 Automated Licensing Market
- Track owners can open/close licensing deals
- Set custom licensing fees for track acquisition
- Automated ownership transfers upon payment
- Built-in studio commission system (7% default)

### 📺 Broadcast Licensing System
- Temporary broadcast licenses with play limits
- Automatic royalty distribution to composers and owners
- Time-based license expiration
- 70/30 royalty split between composer and current owner

### 🔍 Transparent Rights Tracking
- Public verification of track ownership
- License status checking
- Broadcasting rights verification
- Complete audit trail of all transactions

## Architecture

### Core Components

#### NFT System
```clarity
(define-non-fungible-token studio-track uint)
```
Each music track is represented as a unique NFT with an incremental ID.

#### Data Storage
- **track-catalog**: Comprehensive track metadata and ownership info
- **performance-contracts**: Licensing availability and pricing
- **broadcast-licenses**: Active broadcasting permissions and usage limits

#### Key Constants
- **studio-manager**: Contract deployer with administrative privileges
- **studio-cut-percentage**: 7% commission on all licensing deals
- **Error codes**: Standardized error handling system

## Getting Started

### Prerequisites
- Stacks blockchain development environment
- Clarity smart contract deployment tools
- STX tokens for transactions

### Deployment
1. Deploy the contract to Stacks blockchain
2. The deployer becomes the `studio-manager`
3. Studio cut percentage is set to 7% by default

### Basic Workflow
1. **Artists** register their tracks using `record-new-track`
2. **Track owners** can open licensing deals with `open-licensing-deal`
3. **Buyers** acquire track rights using `acquire-track-rights`
4. **Broadcasters** secure temporary licenses with `secure-broadcast-license`

## Contract Functions

### Read-Only Functions

#### `get-track-info`
```clarity
(get-track-info (track-id uint))
```
Returns complete track information including title, composer, genre, and royalty rates.

#### `check-performance-contract`
```clarity
(check-performance-contract (track-id uint))
```
Checks if a track is available for licensing and returns pricing information.

#### `verify-broadcast-license`
```clarity
(verify-broadcast-license (track-id uint) (broadcaster principal))
```
Verifies if a broadcaster has valid licensing for a specific track.

#### `identify-track-owner`
```clarity
(identify-track-owner (track-id uint))
```
Returns the current NFT owner of a track.

### Public Functions

#### `record-new-track`
```clarity
(record-new-track 
    (song-title (string-utf8 100))
    (audio-fingerprint (buff 32))
    (genre-category (string-utf8 50))
    (performance-royalty uint))
```
Registers a new track and mints an NFT to the caller.

**Parameters:**
- `song-title`: Track title (max 100 characters)
- `audio-fingerprint`: Unique 32-byte audio identifier
- `genre-category`: Music genre classification
- `performance-royalty`: Per-play royalty amount in microSTX

#### `open-licensing-deal`
```clarity
(open-licensing-deal (track-id uint) (licensing-fee uint))
```
Makes a track available for purchase at the specified price.

#### `close-licensing-deal`
```clarity
(close-licensing-deal (track-id uint))
```
Removes a track from the licensing market.

#### `acquire-track-rights`
```clarity
(acquire-track-rights (track-id uint))
```
Purchases full ownership rights to a track, transferring the NFT to the buyer.

**Payment Distribution:**
- 7% to studio manager
- 93% to current track owner

#### `secure-broadcast-license`
```clarity
(secure-broadcast-license (track-id uint) (license-duration uint) (play-limit uint))
```
Purchases temporary broadcasting rights for a specified duration and play count.

**Royalty Distribution:**
- 70% to original composer
- 30% to current track owner (if different from composer)

## Usage Examples

### Registering a New Track
```clarity
;; Artist registers their new song
(contract-call? .licensync record-new-track 
    u"My Amazing Song" 
    0x1234567890abcdef1234567890abcdef12345678 
    u"Pop" 
    u1000) ;; 1000 microSTX per play
```

### Opening a Licensing Deal
```clarity
;; Track owner makes their track available for 100 STX
(contract-call? .licensync open-licensing-deal u1 u100000000) ;; 100 STX in microSTX
```

### Acquiring Track Rights
```clarity
;; Buyer purchases full rights to track #1
(contract-call? .licensync acquire-track-rights u1)
```

### Securing Broadcast License
```clarity
;; Radio station gets license for 1000 blocks, 500 plays
(contract-call? .licensync secure-broadcast-license u1 u1000 u500)
```

## Economic Model

### Revenue Streams
1. **Studio Commission**: 7% on all track acquisitions
2. **Per-Play Royalties**: Ongoing revenue from broadcast licenses
3. **Licensing Fees**: One-time payments for full ownership transfers

### Royalty Distribution
- **Broadcast Royalties**: 70% composer, 30% current owner
- **Licensing Sales**: 93% seller, 7% studio

### Cost Structure
- **Registration**: Only gas fees for minting NFT
- **Licensing**: Market-determined pricing by track owners
- **Broadcasting**: Per-play rates set by original composers

## Security Considerations

### Access Controls
- Only track owners can open/close licensing deals
- Only valid license holders can broadcast content
- Studio manager receives automated commissions

### Error Handling
- `err-manager-only`: Administrative functions restricted
- `err-not-track-owner`: Ownership verification failed
- `err-no-performance-deal`: Track not available for licensing
- `err-payment-insufficient`: Insufficient funds for transaction

### Best Practices
- Verify track ownership before any operations
- Check licensing availability before attempting purchases
- Validate broadcast licenses before content usage
- Monitor license expiration dates

## Development

### Testing
1. Deploy contract to local Stacks development environment
2. Test each function with various scenarios
3. Verify royalty calculations and distributions
4. Test error conditions and edge cases

### Integration
The contract can be integrated with:
- Music streaming platforms
- Radio broadcasting systems
- Digital music marketplaces
- Rights management organizations

### Future Enhancements
- Multi-token support for different cryptocurrencies
- Dynamic royalty rates based on popularity
- Collaborative ownership with multiple composers
- Integration with external music recognition APIs

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: Non-Fungible Token (NFT)
- **Storage**: On-chain metadata with off-chain audio files
- **Precision**: microSTX (1 STX = 1,000,000 microSTX)

## Support

For technical support, integration questions, or feature requests:
- Review the contract code for implementation details
- Test functions in a development environment
- Consult Stacks blockchain documentation for deployment guidance
