## Community Currency Manager

### Overview
This PR introduces a community currency platform that strengthens local economies by keeping economic value within communities through merchant integration and transparent currency exchange.

### Key Features

**User Management**
- Simple user registration with local currency accounts
- Balance tracking for both local currency and STX deposits
- Transaction history monitoring
- Community membership tracking

**Currency Exchange**
- STX to local currency conversion at configurable exchange rates
- Local currency redemption back to STX
- Transparent exchange rate management
- Automatic balance updates

**Merchant System**
- Merchant registration with business details
- Admin verification for trusted merchants
- Category-based merchant organization
- Sales tracking and analytics
- Local currency acceptance integration

**Transaction Processing**
- Peer-to-peer local currency transfers
- Transaction logging with complete history
- Balance verification and protection
- Atomic transaction processing

**Economic Tracking**
- Total currency in circulation monitoring
- Merchant adoption metrics
- Sales volume tracking
- Economic impact measurement

### Contract Functions

**Public Functions - Users:**
- `register-user` - Join as community member
- `deposit-stx-for-local-currency` - Convert STX to local currency
- `redeem-local-currency-for-stx` - Convert back to STX

**Public Functions - Transactions:**
- `transfer-local-currency` - Send local currency to other users

**Public Functions - Merchants:**
- `register-merchant` - Register business to accept local currency
- `verify-merchant` - Admin verification of merchants
- `merchant-sale` - Process sales in local currency

**Read-Only Functions:**
- `get-user` - Retrieve user account details
- `get-merchant` - Get merchant information
- `get-transaction` - View transaction details
- `get-exchange-rate` - Check current exchange rate
- `get-total-currency-issued` - Monitor total currency supply

### Technical Details
- **Contract Length:** 200+ lines
- **Data Maps:** 4 (users, merchants, transactions, community-investments)
- **Exchange Model:** STX-backed with configurable rate
- **Transaction Types:** Tracked and logged on-chain

### Currency Model
- Local currency backed by STX deposits in contract
- Exchange rate: Configurable (default 1:1)
- Bidirectional exchange supported
- Transparent reserve tracking

### Merchant Benefits
- Zero platform fees for local currency transactions
- Increased local customer base
- Community business promotion
- Direct currency redemption

### Testing
Run `clarinet check` to verify contract syntax and functionality.

### Benefits
- **Economic Resilience:** Keep money circulating locally
- **Small Business Support:** Reduce dependence on external platforms
- **Community Wealth:** Build local economic strength
- **Transparency:** All transactions on-chain and verifiable