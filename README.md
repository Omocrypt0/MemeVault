# MemeVault 🎭💰

A decentralized tipping service for viral meme creators and social media entertainers built on the Stacks blockchain using Clarity smart contracts.

## Overview

MemeVault enables fans to support their favorite content creators directly on-chain with STX tokens. The contract manages creator vaults, tracks statistics, and handles secure withdrawals while maintaining a small platform fee for sustainability.

## Features

- ✨ **Direct Tipping**: Send STX tips to any creator
- 💼 **Creator Vaults**: Secure storage for accumulated tips
- 📊 **Statistics Tracking**: Monitor tips received and tip counts
- 🚀 **Batch Tipping**: Support multiple creators in one transaction
- 🔒 **Secure Withdrawals**: Creators control their funds
- 💎 **Low Fees**: Only 2% platform fee

## Contract Functions

### Public Functions

#### `tip-creator`
Send a tip to a content creator.

```clarity
(tip-creator (creator principal) (amount uint))
```

**Parameters:**
- `creator`: The principal address of the content creator
- `amount`: Amount of STX to tip (in microSTX: 1 STX = 1,000,000 microSTX)

**Returns:**
- Success: Object with creator, amount-tipped, creator-received, and platform-fee
- Error codes: u102 (invalid amount), u103 (self-tip), u104 (transfer failed)

**Example:**
```clarity
;; Tip a creator 10 STX (10,000,000 microSTX)
(contract-call? .memevault tip-creator 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u10000000)
```

---

#### `withdraw-vault`
Withdraw accumulated tips from your creator vault.

```clarity
(withdraw-vault)
```

**Returns:**
- Success: Amount withdrawn
- Error codes: u101 (insufficient balance), u104 (transfer failed)

**Example:**
```clarity
(contract-call? .memevault withdraw-vault)
```

---

#### `tip-multiple-creators`
Tip multiple creators in a single transaction (max 10 creators).

```clarity
(tip-multiple-creators (creators (list 10 {creator: principal, amount: uint})))
```

**Parameters:**
- `creators`: List of objects containing creator principals and tip amounts

**Example:**
```clarity
(contract-call? .memevault tip-multiple-creators 
  (list 
    {creator: 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7, amount: u5000000}
    {creator: 'SP3FBR2AGK5H9QBDH3EEN6DF8EK8JY7RX8QJ5SVTE, amount: u3000000}
  )
)
```

---

#### `withdraw-platform-fees`
**(Owner Only)** Withdraw accumulated platform fees.

```clarity
(withdraw-platform-fees)
```

**Returns:**
- Success: Amount withdrawn
- Error codes: u100 (owner only), u101 (insufficient balance)

---

### Read-Only Functions

#### `get-vault-balance`
Check a creator's current vault balance.

```clarity
(get-vault-balance (creator principal))
```

**Returns:** uint (balance in microSTX)

---

#### `get-creator-stats`
Get statistics for a creator.

```clarity
(get-creator-stats (creator principal))
```

**Returns:** 
```clarity
{
  tips-received: uint,
  tip-count: uint
}
```

---

#### `get-platform-fees`
View total platform fees collected.

```clarity
(get-platform-fees)
```

**Returns:** uint (fees in microSTX)

---

#### `calculate-fee`
Calculate the platform fee for a given amount.

```clarity
(calculate-fee (amount uint))
```

**Returns:** uint (fee in microSTX)

---

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Action restricted to contract owner |
| u101 | err-insufficient-balance | Insufficient balance for withdrawal |
| u102 | err-invalid-amount | Tip amount must be greater than 0 |
| u103 | err-self-tip | Cannot tip yourself |
| u104 | err-transfer-failed | STX transfer failed |

## Fee Structure

- **Platform Fee**: 2% (200 basis points)
- **Fee Calculation**: `(amount × 200) ÷ 10000`
- **Creator Receives**: 98% of the tip amount

**Example:**
- Tip: 10 STX
- Platform Fee: 0.2 STX
- Creator Receives: 9.8 STX

## Deployment

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) installed
- Stacks wallet for deployment

### Steps

1. **Clone and Setup**
```bash
git clone <your-repo>
cd memevault
clarinet check
```

2. **Test Locally**
```bash
clarinet test
clarinet console
```

3. **Deploy to Testnet**
```bash
clarinet deploy --testnet
```

4. **Deploy to Mainnet**
```bash
clarinet deploy --mainnet
```

## Usage Examples

### For Fans/Tippers

**Tip a single creator:**
```clarity
;; Tip 5 STX to a creator
(contract-call? .memevault tip-creator 
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 
  u5000000)
```

**Tip multiple creators:**
```clarity
;; Support 3 creators at once
(contract-call? .memevault tip-multiple-creators 
  (list 
    {creator: 'SP2J6..., amount: u2000000}
    {creator: 'SP3FB..., amount: u3000000}
    {creator: 'SP1HY..., amount: u1000000}
  )
)
```

### For Creators

**Check your balance:**
```clarity
(contract-call? .memevault get-vault-balance tx-sender)
```

**Withdraw your tips:**
```clarity
(contract-call? .memevault withdraw-vault)
```

**View your statistics:**
```clarity
(contract-call? .memevault get-creator-stats tx-sender)
```

## Security Considerations

- ✅ No self-tipping allowed
- ✅ All transfers validated before execution
- ✅ Creator funds isolated in individual vaults
- ✅ Platform fees separate from creator funds
- ✅ Owner-only fee withdrawal
- ✅ Atomic transactions prevent partial failures

## Development

### Project Structure
```
memevault/
├── contracts/
│   └── memevault.clar
├── tests/
│   └── memevault_test.ts
├── Clarinet.toml
└── README.md
```

### Testing

Create comprehensive tests in `tests/memevault_test.ts`:

```typescript
Clarinet.test({
    name: "Can tip a creator successfully",
    async fn(chain: Chain, accounts: Map<string, Account>) {
        // Test implementation
    }
});
```

## Roadmap

- [ ] Multi-token support (other SIP-010 tokens)
- [ ] Creator profiles and metadata
- [ ] Subscription tiers
- [ ] NFT-gated exclusive content
- [ ] Leaderboard for top creators
- [ ] Referral rewards system

## Contributing

Contributions welcome! Please:
1. Fork the repository
2. Create a feature branch
3. Write tests for new functionality
4. Submit a pull request


**⚠️ Disclaimer**: This smart contract is provided as-is. Always audit smart contracts before deploying to mainnet with real funds.