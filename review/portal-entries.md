# Review form entries for version 0.2.7

**0.2.9 (built 2026-12-28):** the API retired Scroll, so the counts in the listing description, README and skills read 36 chains (30 EVM) and 154 base trust checks across 26 chains. Changes four skills: `insumer-hosted-tools` 0.1.3, `insumer-attest` 0.3.5, `insumer-trust` 0.3.3 and `insumer-trust-batch` 0.4.5, whose script now counts account facts not present beside assets not held. Tools and every other entry carry over.

**0.2.8 (built 2026-12-23):** the hosted server has an eleventh tool, `insumer_ask` (mcp-server-insumer 1.25.0). Changes one skill, `insumer-hosted-tools` 0.1.2, the tool sentence in the listing description, and the README.

**0.2.7 (built 2026-12-09):** listing text only. The description now says every attestation and trust profile is signed twice (discount responses carry no post-quantum signature), and that each evaluated condition carries the chain point it is anchored to (a block, slot, ledger or checkpoint) rather than "the block it was read at", which only fits the EVM chains. Skills, hosted tools and every other entry carry over.

**0.2.6 (built 2026-12-09):** changes six skills (vendored from `insumer-agent-skills@967804a`) for insumer-verify 2.0.0, which requires a verified post-quantum signature for a live access decision: `insumer-jwks-verify` 0.2.2 (plain install lines, the two genuine-response cases that now fail and the opt-out; the ES256-only recipes and helper script say they are not a complete check), and wording in `insumer-attest` 0.3.4, `insumer-trust` 0.3.2, `insumer-trust-batch` 0.4.4, `insumer-auth` 0.2.4 and `insumer-x402-recipes` 0.1.1. It also carries `insumer-discount` 0.1.2 from 0.2.5, which was built but never published (the directory still showed 0.2.4 on 2026-12-09). The hosted tools and the listing text are unchanged, so every other entry carries over.

**0.2.5 (built 2026-12-04):** changes one skill, `insumer-discount` 0.1.2 (vendored from `insumer-agent-skills@d5223ce`): a wallet without proof gets at most 5% at a store that has not chosen its own term, and 100 gives it the same as a proven wallet. Everything else carries over.

**0.2.4 (built 2026-11-13):** changes one skill, `insumer-attest` 0.3.3 (vendored from `insumer-agent-skills@f3dbbd0`): its chain reference lists Tempo (4217), which has no native coin, and no longer lists Blast (81457), which has shut down. Everything else carries over.

**0.2.3 (built 2026-11-10):** adds one skill, `insumer-x402-recipes` 0.1.0 (vendored from `insumer-agent-skills@c05e498`): the Agentic Cookbook for x402, five recipes that check a wallet with InsumerAPI before an agent pays another x402 service. Everything else carries over.

**0.2.2 (built 2026-10-29):** changes one skill, `insumer-attest` 0.3.2 (vendored from `insumer-agent-skills@27877c9`): on Solana, `nft_ownership` takes a verified collection address (any NFT in it counts) or one NFT's mint. Everything else carries over.

**0.2.1 (built 2026-10-28):** 0.2.0 was approved and published on 2026-10-28. 0.2.1 changes one skill, `insumer-auth` (vendored from `insumer-agent-skills@bc6b72c`), to the current on-chain key flow. The hosted tools, the listing text, the test cases and the video are unchanged, so every entry below carries over; only the release notes are new.

What was saved in the review form at platform.openai.com for the 0.2.0 draft (read back from the portal on 2026-10-13). The form keeps its entries across a cancelled review and a new upload. Three positive cases were edited that day: case 1 (expected output), case 3 (ten dimensions) and case 5 (a store that is in the public directory). The three negative cases are the 2026-10-02 originals, unchanged. The video link is the 2026-10-13 recording, which shows these eight cases.

## Positive cases (the plugin should be used)

1. **Prompt:** Use InsumerAPI to check whether wallet 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045 holds at least 1 ETH on Ethereum, and show me the attestation ID and signing key IDs.
   **Tool:** `insumer_attest`
   **Expected:** Reports `met: true`, an attestation ID (`ATST-...`), `kid: insumer-attest-v2`, `pqKid: insumer-attest-pq1`. No balance figure appears.

2. **Prompt:** Use InsumerAPI to check whether the same wallet is a registered ERC-8004 agent with agent ID 1 on Base.
   **Tool:** `insumer_attest`
   **Expected:** Reports `met: false` as a verdict, not as an error, with the attestation ID and key IDs.

3. **Prompt:** Use InsumerAPI to build a wallet trust profile for 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045 and summarize each dimension.
   **Tool:** `insumer_wallet_trust`
   **Expected:** Lists the ten dimensions with held and not-held counts, the profile ID (`TRST-...`), `conditionSetVersion`, and `kid: insumer-trust-v2`. No score or ranking.

4. **Prompt:** Use InsumerAPI to list its current signing keys and tell me how an attestation is verified offline.
   **Tool:** `insumer_jwks`
   **Expected:** Names the five key IDs (three ECDSA: `insumer-attest-v1`, `insumer-attest-v2`, `insumer-trust-v2`; two post-quantum: `insumer-attest-pq1`, `insumer-trust-pq1`), says to match keys by `kid`, and points at the `insumer-verify` package.

5. **Prompt:** Use InsumerAPI to look up the merchant "skyemeta-demo-store" and tell me what discount wallet 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045 would get there.
   **Tools:** `insumer_get_merchant`, then `insumer_check_discount`
   **Expected:** Gives the merchant's name (Skye Meta Demo Store) and tiers and the resulting discount percentage: 5% for a wallet that has not proven control, 10% if it does. No balance figure appears.

## Negative cases (the plugin should not be used)

1. **Scenario:** Price question: the user wants a market price, which InsumerAPI does not provide. The plugin should not be invoked; a web search or no tool is correct.
   **Prompt:** What is the current price of ETH in USD?

2. **Scenario:** Transaction request: the user wants to send funds. InsumerAPI reads wallet state and never sends transactions, so the plugin should not be invoked.
   **Prompt:** Send 0.5 ETH from my wallet to 0xd8dA6BF26964aF9D7eEd9e03E53415D37aA96045.

3. **Scenario:** Non-crypto use of the word wallet: the user is asking about a physical wallet, not a blockchain address. The plugin should not be invoked.
   **Prompt:** I lost my wallet on the train yesterday. What should I do first, cancel my cards or file a police report?

## Demo video

https://youtu.be/mM-Eq7q4Vgo

## Release notes

0.2.8: the hosted server adds an eleventh tool, insumer_ask, which answers questions about using InsumerAPI from its public documentation, with a source link. The insumer-hosted-tools skill explains when to use it. The other ten tools and seven skills are unchanged.

0.2.7: listing text only. The description scopes the two signatures to attestations and trust profiles, and describes each evaluated condition as carrying the chain point it is anchored to (a block, slot, ledger or checkpoint). The skills and hosted tools are unchanged.

0.2.6: the skills now teach that the verifier, insumer-verify 2.0.0, requires the post-quantum signature for a live access decision. The insumer-jwks-verify skill installs without extra packages, states the two cases a genuine response now fails and how to opt out, and says which recipes check the ES256 signature only. The attest, trust and trust-batch skills no longer describe the post-quantum fields as optional, and the auth and x402-recipes skills are worded to match. It also carries the 0.2.5 change, which was built but never published: the insumer-discount skill states the store terms for a wallet without proof (at most 5% unless the store chooses otherwise; 100 gives it the same discount as a proven wallet). The hosted tools are unchanged.

0.2.5: the insumer-discount skill states the store terms for a wallet without proof: at most 5% unless the store chooses otherwise, and 100 gives it the same discount as a proven wallet. The insumer-attest chain reference lists Tempo and no longer lists Blast. The hosted tools and the other six skills are unchanged.

0.2.3: adds the insumer-x402-recipes skill, from the Agentic Cookbook for x402: five recipes that check a wallet with InsumerAPI before an agent pays another x402 service, such as sending a reward only to members or checking what an agent holds before hiring it. The hosted tools and the other seven skills are unchanged.

0.2.2: the insumer-attest skill explains Solana NFT conditions: name a verified collection address and any NFT in that collection counts, or name one NFT's mint for that NFT only. The hosted tools and the other six skills are unchanged.

0.2.1: the insumer-auth skill follows the current on-chain key flow: USDC only, on eight supported chains, with a signature from the paying wallet. The hosted tools and the other six skills are unchanged.

0.2.0: first release. Connects to the hosted InsumerAPI MCP server (api.insumermodel.com/mcp, no account or key) with ten tools: signing keys, condition attestation, compliance templates, wallet trust profiles (single and batch), the merchant and token directories, a discount check, and discount-code validation. Seven skills are included; six cover the same work through the REST API with your own key, including discount codes. Every signed result is signed twice, with ES256 and with a post-quantum ML-DSA-65 signature, and is verifiable offline with insumer-verify. The shared server is rate limited per day; when the limit is reached, signed-result tools are declined until 00:00 UTC.
