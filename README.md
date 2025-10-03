# BitVault Protocol

**BitVault** is a decentralized protocol for minting Bitcoin-collateralized synthetic assets on the [Stacks blockchain](https://stacks.co/). It enables BTC holders to unlock liquidity, gain exposure to a wide array of assets, and participate in DeFi without giving up custody of their Bitcoin.

---

## 🌐 Overview

BitVault introduces a **trust-minimized synthetic asset system**, using Bitcoin (via Stacks) as over-collateralized backing for on-chain minted tokens that represent:

* Real-world assets (e.g., stocks, commodities)
* Cryptocurrencies
* Stablecoins and other financial primitives

Users interact with the protocol via **vaults**, which hold BTC as collateral to mint synthetic assets. The system ensures safety through **decentralized oracles**, **automated liquidations**, **insurance funds**, and **dynamic interest models** based on utilization.

---

## 🏗 System Architecture

```plaintext
+------------------+       +------------------------+       +-------------------+
|   BTC Collateral | <---> |   BitVault Vaults     | <---> | Synthetic Assets  |
+------------------+       +------------------------+       +-------------------+
                                |
                                v
                         +-------------------+
                         | Decentralized     |
                         | Oracle Network    |
                         +-------------------+
                                |
                                v
+------------+        +---------------------+       +-------------------+
| Governance | <----> | Liquidity Pools &   | <---> | Trading Engine     |
| (DAO)      |        | Yield Mechanisms    |       | (AMM + Limit Book) |
+------------+        +---------------------+       +-------------------+
                                |
                                v
                         +--------------------+
                         | Insurance Mechanism |
                         +--------------------+
```

---

## 📜 Smart Contract Architecture

The BitVault protocol is implemented in Clarity (Stacks smart contract language), organized into modular components for governance, vault management, asset pricing, trading, and insurance.

### 🔑 Core Modules

| Module                    | Purpose                                                                                         |
| ------------------------- | ----------------------------------------------------------------------------------------------- |
| **Governance**            | Community-managed decisions over protocol parameters, upgrades, and proposals                   |
| **Vaults**                | Manages CDPs (Collateralized Debt Positions), including minting, burning, and liquidation logic |
| **Oracles**               | Decentralized price feeds with expiry validation                                                |
| **Synthetic Assets**      | Manages supply, balances, and mint/burn of synthetic tokens                                     |
| **Liquidity Pools (AMM)** | Enables trading and yield through LP token rewards                                              |
| **Limit Orders**          | Off-chain-style limit order book for advanced trading                                           |
| **Insurance**             | Covers undercollateralized losses via community-funded insurance pool                           |
| **Flash Loans**           | Zero-collateral loans within a single transaction for arbitrage and liquidation purposes        |

---

## 🔄 Data Flow Overview

### Minting a Synthetic Asset

1. **User deposits BTC** into a vault.
2. Protocol validates collateral ratio (≥ 150%).
3. Synthetic tokens are minted and allocated to the user.
4. Vault state is updated with new debt and collateral.

### Oracle Price Update

1. Authorized oracle submits new price for an asset.
2. Price is stored with timestamp and source.
3. All collateral and liquidation checks depend on fresh prices (max 1-hour expiry).

### Liquidation Process

1. Vaults below the **120%** collateral threshold are marked for liquidation.
2. Liquidators repay part/all of the vault debt.
3. Collateral is seized with a **10% penalty**, and the remainder returned to the vault owner.

### Flash Loans

1. Borrower requests a flash loan.
2. Funds are temporarily transferred to the borrower.
3. Callback function is executed.
4. If funds + fee aren't returned in the same transaction, the loan fails atomically.

---

## 📦 Key Protocol Constants

| Constant                      | Value    | Description                                   |
| ----------------------------- | -------- | --------------------------------------------- |
| `MIN-COLLATERALIZATION-RATIO` | `150%`   | Minimum collateral ratio for vaults           |
| `LIQUIDATION-THRESHOLD`       | `120%`   | Vaults below this ratio can be liquidated     |
| `LIQUIDATION-PENALTY`         | `10%`    | Collateral penalty applied during liquidation |
| `PROTOCOL-FEE`                | `0.5%`   | General protocol fee on services              |
| `FLASH-LOAN-FEE-RATE`         | `0.09%`  | Fee for using flash loans                     |
| `ORACLE-PRICE-EXPIRY`         | `1 Hour` | Max age for price data                        |

---

## 🧩 Key Features

* 🏛 **Bitcoin-Backed Vaults**: Use BTC as collateral to mint synthetic assets.
* ⚖️ **Over-Collateralized CDPs**: Secure vaults requiring 150%+ backing.
* 🧠 **Decentralized Oracle Network**: Time-sensitive, governance-authorized pricing.
* 💥 **Automated Liquidation Engine**: Keeps the system solvent and efficient.
* 💰 **AMM Liquidity Pools + LP Rewards**: Passive income through staking.
* 🧾 **Limit Order Book**: Place buy/sell orders at defined prices.
* ⏳ **Staking + Yield Distribution**: Earn protocol fees by locking tokens.
* 🛡 **Insurance Fund**: Mitigates risks from undercollateralized vaults.
* ⚡ **Flash Loans**: No upfront collateral for arbitrage, liquidations, and more.
* 🗳 **Governance Proposals & Voting**: Community-driven evolution.

---

## 🛡 Governance and Security

* Protocol upgrades and parameter changes are governed via on-chain proposals.
* Only the governance address can:

  * Add new synthetic assets
  * Approve oracle addresses
  * Pause/resume the protocol
  * Change collateralization ratios or trading parameters

---

## 📚 Developer & Integrator Notes

* **Precision**: All financial calculations use a `PRECISION-FACTOR` of `1,000,000` (6 decimal places).
* **Collateral Management**: Each vault is mapped by `(owner, asset-id)` for multi-asset collateral strategies.
* **Trading Pairs**: Support for custom fee AMMs and pair-level reserve tracking.
* **Oracles**: Must be authorized via governance and can push asset prices via `update-price`.

---

## 🚧 Future Roadmap (Suggested)

* zk-Oracles for confidential pricing
* Cross-chain synthetic asset settlement
* NFT-backed collateral vaults
* Auto-compounding LP vaults
* Integration with Stacks Layer-2s

---

## 📄 License & Audits

**License**: Open-source, MIT or GPL (TBD)

**Audit Status**: Pending (Recommend thorough formal verification before mainnet deployment)

---

## 💬 Get Involved

* Join the governance DAO and propose changes
* Become a price oracle and support decentralization
* Build front-ends, dashboards, and integrations
* Participate in liquidity mining and yield farming
