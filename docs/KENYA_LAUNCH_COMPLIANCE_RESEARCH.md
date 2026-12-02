# KAA NAMI — Kenya launch compliance research

**Prepared:** 1 December 2026  
**Status:** Preliminary issue-spotting only — not legal advice or a legal opinion.  
**Release rule:** Do not publicly launch the rental brokerage or move-money workflows until a Kenyan advocate and the relevant regulator/payment provider have reviewed the structure.

## 1. Estate agency registration — critical issue for the rental marketplace

The current consolidated Estate Agents Act (Cap. 533), dated 20 June 2025, defines “practice as an estate agent” to include bringing together (or taking steps to bring together) a prospective lessor and lessee, as well as negotiating letting terms as an intermediary. The Act also treats a person as practising where payment is received for those acts, including acts done by an employee or someone acting on their behalf. Section 18 restricts individuals, partnerships and bodies corporate from practising unless the relevant practising individuals/partners/directors are registered; section 19 requires an EARB-approved indemnity bond or insurance policy. The statutory definition makes paid lead-generation and renter/landlord matching a material regulatory risk even where a contributor does not negotiate the rent.

KAA NAMI's rental introduction workflow, house leads, landlord/renter matching and success-based commission may fall within regulated estate agency activity. Calling participants “community scouts”, “contributors” or “house hunters” does not by itself make the activity exempt. The legal classification depends on what they actually do, how they are paid, and how KAA NAMI operates.

**Before launch, obtain written Kenyan legal advice on:**
- Whether KAA NAMI itself must be registered as an estate agency or structured through a registered estate-agent firm.
- Whether the company's directors or staff who perform letting-related duties must be registered.
- Whether community contributors may submit leads for a reward, and which activities would amount to practising as an estate agent.
- Whether only licensed estate-agent partners may verify, introduce, negotiate or coordinate rental transactions.
- Required annual practising certificates, professional indemnity/indemnity cover, company registration and records.

Until counsel confirms the structure, do not assume that an unlicensed scout can lawfully earn a commission for arranging a rental introduction.

## 2. Data protection and ODPC registration — critical issue

KAA NAMI may process National ID images, names, phone numbers, exact pickup/destination addresses, property photographs, booking messages, payment references, masked payout details and provider documents.

The Data Protection Act, 2019 section 18 requires controller/processor registration subject to the registration regulations. ODPC's current FAQ describes the small-entity exemption as requiring **both** annual turnover below KSh 5 million and fewer than 10 employees, and lists property management (including selling land) and transport services firms among categories not exempt from mandatory registration. KAA NAMI should obtain an ODPC/legal determination of its correct category and register where required.

The Act's principles require lawful, fair and transparent processing, purpose limitation, data minimisation, accuracy, retention limitation and safeguards. ODPC's current FAQ and 2026 cross-border guidance classify property details as sensitive personal data, requiring heightened safeguards. Cross-border transfer of sensitive personal data requires explicit consent and confirmation of appropriate safeguards under section 49(1). Before collecting IDs, property details or live customer information:
- Publish a clear privacy notice and provider data-processing notice.
- Identify the lawful basis and specific purpose for each field/document.
- Collect only documents actually needed; avoid unnecessary copies and restrict access.
- Set retention/deletion periods for rejected applications, inactive providers, old evidence and disputes.
- Establish data-subject access, correction, objection and deletion request handling.
- Use written processor agreements and access controls with hosting, storage, messaging and payment vendors.
- Complete a DPIA screening; commission a full DPIA before launch if the processing is likely to create high risk.
- Prepare an incident-response process. Section 43 requires controller notification to the Data Commissioner within 72 hours where a breach creates a real risk of harm; a processor must notify the controller without delay and, where reasonably practicable, within 48 hours.

### Cross-border hosting

The separate development Supabase project is in the EU (eu-west-1). No production customer data has been copied there. ODPC's 2026 Guidance Notes confirm that cloud hosting outside Kenya is a cross-border transfer. They also clarify that the Data Protection Act's localisation rule is not a blanket requirement for all private-sector data: section 50 and regulation 26 apply to specified strategic-state-interest processing (such as civil registration, elections, public-finance systems, protected computer systems, basic education and primary/secondary healthcare). KAA NAMI must still assess whether any system or dataset falls within those categories or designated critical infrastructure. Before placing real Kenyan personal data in a foreign region or with an overseas processor, obtain advice on sections 48–50 of the Act and regulations 40–48 of the General Regulations; document the transfer basis, destination, safeguards, processor/sub-processor contracts, audit rights, onward-transfer restrictions and retention/deletion. For sensitive personal data transferred abroad, obtain the explicit consent and appropriate-safeguards confirmation required by section 49(1). The production hosting region has not been verified in this audit; do not copy live customer data into the development EU project.

## 3. Consumer protection and online agreements

The Consumer Protection Act, 2012 distinguishes internet agreements (text-based internet communications) from remote agreements (the parties are not present together). Important threshold caveat: section 17(4) applies sections 31–33 to an internet agreement only where the consumer's total potential payment obligation, excluding borrowing costs, exceeds a prescribed amount; section 17(6) applies sections 36–38 to remote agreements on the same prescribed-amount basis. This research did not identify an enacted primary-source instrument specifying that monetary threshold. A Kenyan advocate should confirm whether a threshold has been prescribed and how it applies to the KSh 2,000 rental introduction fee and moving quotations. Do not assume the detailed cancellation provisions automatically apply to every low-value transaction. As a prudent product standard, KAA NAMI should nevertheless provide clear pre-contract disclosures, an express accept/decline and error-correction step, and a durable written copy of the agreed service/quote and terms. The Act provides cancellation rights in specified cases where applicable disclosure/agreement requirements are not met.

Before a tenant or moving customer pays, show and retain:
- The supplier/provider identity and the exact service being booked.
- Pickup/destination, date, scope, exclusions and any special conditions.
- The complete customer price and any additional charges.
- The provider's insurance status and what that does — and does not — cover.
- The 20% KAA NAMI commission deduction disclosed to providers before they quote/accept; customer-facing price remains the complete quoted amount.
- Cancellation, refund, delay, damage, loss and dispute rules.
- The payment recipient, receipt/reference and support route.

Deliver a durable booking/quote/terms copy to the customer. The agreed cancellation/refund policy is a product starting point and needs legal review before being presented as final legal terms.

## 4. Payment collection and provider payouts — critical regulatory issue

The current consolidated National Payment System Act (Cap. 491A), dated 4 November 2025, section 11 addresses regular acceptance of money or payment instructions for making payment on another person's behalf and lists the permitted categories of recipient; section 12 prohibits conducting payment-service-provider business without authorisation. KAA NAMI's proposed Move Me Home flow — collecting the full customer price and later remitting 80% to the provider — therefore raises a material third-party-payment/payment-services question that must be answered in writing by a Kenyan payments lawyer and the selected authorised provider. This is a legal classification question, not a conclusion that KAA NAMI necessarily requires its own PSP licence.

**Recommended direction:** use a CBK-authorised payment service provider that explicitly supports the marketplace/merchant collection and provider settlement arrangement. Have the licensed provider handle the regulated collection/settlement flow and confirm whether split settlement, delayed settlement, refunds and provider payouts are supported. Do not hold customer funds in an ordinary KAA NAMI account or describe the service as escrow without legal advice.

The CBK's Directory of Authorized Payment Service Providers (10 August 2026) includes providers authorised for merchant payment processing, including Safaricom PLC and other processors. Verify the latest directory and each provider's approved service scope and written marketplace/payout capability before selecting one. A Daraja API account or a merchant shortcode alone does not establish that KAA NAMI may operate as a payment service provider. CBK published a Draft National Payment System Policy and Draft National Payment System Bill on 21 September 2026; the CBK page labels them as drafts and public-participation material. They are not treated as enacted law in this checklist as at 2 December 2026; monitor the legislative status before launch.

The development application currently records payment references and payout records for testing only. It does not collect real money or initiate M-Pesa/bank transfers. Keep payment UI disabled until the merchant account, licensed provider, signed callbacks/webhooks, idempotency, reconciliation, refunds and payout controls are implemented and tested.

## 5. Moving-service insurance and liability

The product accepts insured and uninsured movers, with clear disclosure. Before launch, an insurance broker and Kenyan lawyer should review:
- Whether the provider's policy actually covers household goods in transit, loading/unloading, theft, accidental damage, subcontractors and hired workers.
- Policy exclusions, excess/deductible, geographical limits, vehicle use and expiry.
- Whether the provider needs public liability, employer/work-injury or commercial motor cover.
- What KAA NAMI is liable for as marketplace/operator and what must be in the customer/provider agreements.
- Evidence, claim deadlines, investigation, refunds and dispute escalation.

Do not label a provider “insured” merely because a file was uploaded; verify the policy, insurer, scope and validity. Do not promise insurance protection for an uninsured provider.

## 6. Business, tax and operational matters

Before public launch, confirm:
- KAA NAMI's legal entity, BRS registration, beneficial ownership and business permits.
- KRA obligations for platform commission revenue, VAT registration/charging, withholding tax and provider statements.
- Provider vetting, identity verification, driver licences, vehicle/logbook checks and worker safety.
- Customer support coverage, complaint handling, fraud monitoring and records retention.
- Terms for the 20% moving commission, provider cancellation, no-show, damage and payment disputes.

## 7. Required professional sign-offs before launch

1. **Property/estate-agency lawyer:** written opinion on KAA NAMI's rental matching, paid contributors/scouts, company/director registration and use of licensed estate-agent partners.
2. **Data protection professional/ODPC:** registration status, DPIA screening, privacy notice, retention schedule, processor agreements and cross-border safeguards.
3. **Payments lawyer + CBK-authorised PSP:** written confirmation that the collection and 80% provider settlement model is supported and lawful; refund/payout arrangements.
4. **Insurance broker + lawyer:** goods-in-transit, motor, worker and platform liability cover and accurate customer disclosures.
5. **Tax adviser/accountant:** commission, VAT, provider records and tax treatment.
6. **Operations sign-off:** tested customer/provider/admin journeys, incident response, cancellations, refunds, disputes, payout reconciliation and customer support.

## Primary sources

- [Estate Agents Act (Cap. 533), current consolidated version dated 20 June 2025 — Kenya Law](https://kenyalaw.org/akn/ke/act/1984/17/eng@2025-06-20)
- [EARB-hosted Estate Agents Act PDF](https://www.estateagentsboard.or.ke/Estate%20Agents%20Act%2017%20of1984.pdf)
- [EARB public notice to consumers of estate-agent services](https://estateagentsboard.or.ke/public-notice-consumers-of-estate-agents-services/)
- [EARB public notice on unregistered agents](https://estateagentsboard.or.ke/public-notice-unregistered-agents/)
- [Data Protection Act, 2019 — Kenya Law](https://kenyalaw.org/akn/ke/act/2019/24/)
- [ODPC Data Protection Laws and Regulations](https://odpc.go.ke/data-protection-laws-kenya/)
- [ODPC registration FAQs](https://www.odpc.go.ke/faqs/)
- [ODPC Data Protection (Registration of Data Controllers and Data Processors) Regulations, 2021](https://www.odpc.go.ke/wp-content/uploads/2024/03/THE-DATA-PROTECTION-REGISTRATION-OF-DATA-CONTROLLERS-AND-DATA-PROCESSORS-REGULATIONS-2021.pdf)
- [ODPC Guidance Notes for Cross-border Data Transfers (2026)](https://odpc.go.ke/wp-content/uploads/2026/09/ODPC-%E2%80%93-Guidance-Notes-for-Cross-border-Data-Transfers.pdf)
- [Consumer Protection Act, 2012 — Kenya Law](https://kenyalaw.org/akn/ke/act/2012/46/eng%402022-12-31)
- [National Payment System Act (Cap. 491A), current consolidated version dated 4 November 2025 — Kenya Law](https://kenyalaw.org/akn/ke/act/2011/39/eng@2025-11-04)
- [CBK draft National Payment System Policy and Draft Bill, 21 September 2026](https://www.centralbank.go.ke/2026/09/21/draft-national-payment-system-policy-and-national-payment-system-bill-2026/)
- [National Payment System Act, 2011 — CBK PDF](https://www.centralbank.go.ke/wp-content/uploads/2016/08/NATIONAL-PAYMENT-SYSTEM-ACT-No-39-of-2011-21.pdf)
- [CBK Directory of Authorized Payment Service Providers — 10 August 2026](https://www.centralbank.go.ke/wp-content/uploads/2026/09/Directory-of-Authorized-Payment-Service-Providers-August-10-2026.pdf)
- [Safaricom Daraja Developer Portal](https://developer.safaricom.co.ke/)
- [Safaricom Daraja Business-to-Customer API documentation](https://developer.safaricom.co.ke/apis/BusinessToCustomer)

*This document is an internal launch checklist, not a substitute for legal advice. Recheck the latest legislation, regulations, CBK directory and regulator guidance immediately before launch.*
