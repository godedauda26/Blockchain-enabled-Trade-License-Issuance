# 🏢 Blockchain-Enabled Trade License Issuance System

A comprehensive smart contract system built on Stacks blockchain for managing trade license issuance, verification, and lifecycle management. This system provides transparent, immutable, and decentralized handling of business licensing processes.

## 🌟 Features

### 📋 Core License Management
- ✅ **License Issuance**: Issue new trade licenses with complete business information
- 🔄 **License Renewal**: Extend license validity with payment processing
- 🚫 **License Suspension**: Temporary suspension with reason tracking
- ✅ **License Reactivation**: Restore suspended licenses
- ❌ **License Revocation**: Permanent license cancellation
- 🔄 **License Transfer**: Transfer ownership between principals

### 👥 Authority Management
- 🛡️ **Authorized Issuers**: Manage authorized license issuing entities
- 🔒 **Access Control**: Contract owner and issuer-level permissions
- 💰 **Fee Management**: Dynamic fee setting for licenses and renewals

### 🔍 Verification & Tracking
- 📊 **License Status Tracking**: Real-time status monitoring
- 📈 **Renewal History**: Complete renewal audit trail
- 🚨 **Suspension Tracking**: Detailed suspension records
- 🔍 **Business Registry**: Unique business name validation
- 👤 **Owner Portfolio**: Track all licenses per owner

## 🏗️ Contract Architecture

### 📊 Data Structures

#### License Record
```clarity
{
  owner: principal,
  business-name: (string-ascii 100),
  business-type: (string-ascii 50),
  issue-date: uint,
  expiry-date: uint,
  status: (string-ascii 20),
  jurisdiction: (string-ascii 50),
  contact-info: (string-ascii 200)
}
```

#### License Status Types
- `"active"` - Currently valid license
- `"suspended"` - Temporarily suspended
- `"revoked"` - Permanently revoked
- `"expired"` - Past expiry date (computed)

### 🔐 Access Control

- **Contract Owner**: Full system administration rights
- **Authorized Issuers**: Can issue, suspend, reactivate, and revoke licenses
- **License Owners**: Can renew, transfer, and update contact information

## 🚀 Usage Guide

### 🎯 For Contract Administrators

#### Add Authorized Issuer
```clarity
(contract-call? .trade-license-contract add-authorized-issuer 'SP1AUTHORITY...)
```

#### Set License Fees
```clarity
(contract-call? .trade-license-contract set-license-fee u2000000) ;; 2 STX
(contract-call? .trade-license-contract set-renewal-fee u1000000) ;; 1 STX
```

### 🏢 For License Issuers

#### Issue New License
```clarity
(contract-call? .trade-license-contract issue-license
  'SP1BUSINESS...                    ;; owner
  "Acme Corp"                       ;; business-name
  "Technology"                      ;; business-type
  u52560                           ;; duration (1 year in blocks)
  "California"                     ;; jurisdiction
  "contact@acme.com"               ;; contact-info
)
```

#### Suspend License
```clarity
(contract-call? .trade-license-contract suspend-license
  u1                                   ;; license-id
  "Regulatory non-compliance"         ;; reason
)
```

### 💼 For License Owners

#### Renew License
```clarity
(contract-call? .trade-license-contract renew-license
  u1        ;; license-id
  u52560    ;; duration (1 year)
)
```

#### Transfer License
```clarity
(contract-call? .trade-license-contract transfer-license
  u1                    ;; license-id
  'SP1NEWOWNER...       ;; new-owner
)
```

#### Update Contact Information
```clarity
(contract-call? .trade-license-contract update-contact-info
  u1                           ;; license-id
  "newemail@business.com"      ;; new-contact-info
)
```

### 🔍 For License Verification

#### Check License Validity
```clarity
(contract-call? .trade-license-contract is-license-valid u1)
```

#### Get License Details
```clarity
(contract-call? .trade-license-contract get-license u1)
```

#### Get License by Business Name
```clarity
(contract-call? .trade-license-contract get-license-by-business "Acme Corp")
```

#### Get Owner's All Licenses
```clarity
(contract-call? .trade-license-contract get-owner-licenses 'SP1OWNER...)
```

## 💰 Fee Structure

| Operation | Default Fee | Configurable |
|-----------|-------------|-------------|
| New License | 1 STX | ✅ |
| License Renewal | 0.5 STX | ✅ |
| Transfer | Free | ❌ |
| Status Updates | Free | ❌ |

## 🛡️ Security Features

### ✅ Input Validation
- Business name uniqueness enforcement
- License status validation
- Ownership verification
- Authority permission checks

### 🔒 Access Control
- Multi-level permission system
- Contract owner privileges
- Authorized issuer restrictions
- Owner-specific operations

### 💾 Data Integrity
- Immutable license history
- Audit trail for all operations
- Suspension reason tracking
- Renewal history preservation

## 🧪 Testing

Run the test suite:
```bash
npm install
npm test
```

## 📊 Error Codes

| Code | Error | Description |
|------|-------|-------------|
| u100 | `err-owner-only` | Operation restricted to contract owner |
| u101 | `err-not-found` | License not found |
| u102 | `err-unauthorized` | Insufficient permissions |
| u103 | `err-already-exists` | Business name already registered |
| u104 | `err-invalid-status` | Invalid license status for operation |
| u105 | `err-expired` | License has expired |
| u106 | `err-insufficient-payment` | Payment amount insufficient |

## 📈 Monitoring & Analytics

### 📊 Available Read Functions
- `get-license-counter`: Total licenses issued
- `get-license-fee`: Current licensing fee
- `get-renewal-fee`: Current renewal fee
- `get-license-status`: Real-time status with expiry check
- `get-suspension-info`: Suspension details
- `get-renewal-history`: Complete renewal trail
- `is-authorized-issuer`: Authority verification

## 🔧 Development

### Prerequisites
- [Clarinet](https://docs.hiro.so/stacks/clarinet)
- Node.js 16+
- TypeScript

### Setup
```bash
clarinet check          # Verify contract syntax
clarinet test           # Run unit tests
clarinet console        # Interactive testing
```

### Deployment
```bash
clarinet deploy         # Deploy to devnet
```

## 📝 License

This project is licensed under the MIT License 


Built with ❤️ on Stacks Blockchain 🟠
