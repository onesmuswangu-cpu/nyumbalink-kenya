# KAA NAMI — ODPC preparation pack

**INTERNAL WORKING DOCUMENT — NOT A REGISTRATION, LEGAL OPINION OR APPROVED PUBLIC POLICY**

Prepared for development and compliance planning. This pack does not authorise live processing, paid rental introductions, public launch, or production changes. Confirm the registered legal entity, EARB position and processing roles with Kenyan counsel before submitting an ODPC application.

## 1. Purpose and current boundary

Prepare KAA NAMI to assess and meet its obligations under the Data Protection Act, 2019 and the Data Protection Regulations. Work in this document is preparatory only.

- Use synthetic/test data in development.
- Do not copy production or real customer identity documents into development.
- Do not collect new real customer/provider data for testing.
- Do not publish this document as the customer privacy notice.
- Do not submit an ODPC application or pay a fee until the legal entity, controller/processor roles and applicable registration category are confirmed.

## 2. Preliminary role assessment

KAA NAMI is likely to determine the purposes and means of processing data for its own rental and moving-platform services, making it a likely data controller for at least some processing. Hosting, email, storage, analytics and payment vendors may act as processors or independent controllers depending on their actual services and contracts.

This is a preliminary working assessment, not a final classification. Map each vendor and each processing activity separately. A company may be both a controller and a processor for different activities.

## 3. Data inventory and minimum-necessary controls

| Data group | Examples | Purpose | Proposed access / safeguards |
|---|---|---|---|
| Account and contact | Name, email, phone, account role | Account, support, service communication | User and authorised support/admin; role-based access |
| Rental request | County, town/area, budget, house type, move-in date, preferences | Find a suitable rental | Assigned contributor sees only minimum request details; no unnecessary identity documents |
| Landlord/property | Owner/agent name and contact, authority evidence, listing details, photos/video, property location | Verify and present a listing | Private contact and authority evidence restricted; public listing view exposes only approved fields |
| Contributor | Application details, counties/areas, experience, lead submissions | Approve and manage contributors | Applicant and authorised reviewer; prevent cross-contributor access |
| Provider identity | ID documents, business registration, licences, insurance, vehicle documents, staff documents | Provider and staff verification | Private bucket; short-lived signed access for authorised reviewers only |
| Moving booking | Pickup/destination addresses, move date, belongings description, customer/provider messages | Quote, coordinate and perform a move | Exact addresses restricted to customer, authorised staff and assigned provider at the approved workflow stage |
| Job evidence | Before/after photos, incident evidence, completion confirmation | Delivery evidence and dispute resolution | Booking customer, assigned provider and authorised admin only |
| Payment and payout | Payment reference/status, amount, masked account details, refund/payout records | Reconciliation, refunds, settlement, accounting | Finance/admin roles and authorised payment provider; never store card credentials |
| Support, safety and audit | Complaints, reports, access/security logs, moderation decisions | Support, safety, fraud prevention and accountability | Need-to-know access; documented retention |

Before launch, add the exact fields actually used by the production app, data source, lawful basis, recipient/vendor, storage country, retention period and deletion method for every field.

## 4. Purpose and lawful-basis register — to be completed

For every processing activity, record:
1. Specific purpose.
2. Categories of data and data subjects.
3. Lawful basis under the Act and why it fits.
4. Whether consent is required and how it is recorded/withdrawn.
5. Whether data is shared, with whom, and at what workflow stage.
6. Retention period and deletion trigger.
7. Security/access controls.
8. Data-subject rights route.

Do not treat consent as a blanket lawful basis for all processing. Separate service-essential processing from optional marketing, analytics or other optional purposes. Obtain legal review of the basis for identity verification, contributor referrals, property/landlord information, exact location and fraud prevention.

## 5. DPIA screening

A formal DPIA is required before processing where the nature, scope, context and purposes are likely to result in high risk to individuals' rights and freedoms. KAA NAMI should complete a documented DPIA screening before launch because the planned service combines identity/vehicle documents, exact home addresses, location data, photos/video, third-party introductions, payment/dispute records and multiple user roles.

Screen and document at least:
- Collection and verification of identity and vehicle documents.
- Processing and disclosure of precise pickup/destination addresses.
- Property/landlord evidence and private contact details.
- Sharing renter requests with community contributors.
- Cross-border hosting and vendor access.
- Payment, payout, dispute and fraud workflows.
- Any future GPS/live tracking, profiling or automated decisions.

If the screening concludes a DPIA is required, complete it before the relevant processing begins. Assess necessity and proportionality, risks to each affected group, mitigations, residual risk and whether prior consultation with ODPC is required. Do not enable live GPS or new high-risk features without a fresh assessment.

## 6. Data-subject rights and request handling

Create a monitored privacy contact channel and a case log for requests to:
- Be informed about processing.
- Access personal data.
- Correct inaccurate or misleading data.
- Object to processing.
- Request deletion where the law permits.

Proposed workflow: acknowledge the request; verify identity proportionately; record the request and date; identify all relevant systems/vendors; assess statutory exceptions and retention duties; respond within the applicable legal deadline; record completion and any reason for refusal. Do not promise unconditional deletion where a lawful retention duty applies.

## 7. Retention and deletion schedule — owner/legal approval needed

Do not invent one universal retention period. Set and approve periods by record type:
- Unsuccessful/rejected contributor and provider applications, including ID evidence.
- Active provider and staff verification.
- Rental requests, leads and expired property listings.
- Booking messages, addresses, photos and completion evidence.
- Payment, payout, refund, tax and accounting records.
- Complaints, disputes, insurance claims and legal holds.
- Security logs and access records.

For each category, define the trigger, approved period, legal basis for any longer retention, deletion/anonymisation method, backup expiry and vendor deletion confirmation. Restrict ID images and exact addresses for as short a period as the verified purpose and legal duties allow.

## 8. Processor and cross-border register

Create a vendor register covering database, file storage, hosting/CDN, email, SMS/WhatsApp, analytics, support tools, payment providers, identity verification and backups. For each vendor record:
- Legal name and service.
- Controller/processor or independent-controller role.
- Data categories and purposes.
- Processing and backup locations, including onward subprocessors.
- Contract/data-processing terms, confidentiality and security obligations.
- Breach notification route and assistance.
- Retention/deletion and data return.
- International-transfer mechanism and evidence of safeguards/consent where required.

Confirm the actual production hosting region before launch. The development project is separate and must not receive production customer data. For any transfer of sensitive personal data outside Kenya, obtain legal confirmation of the applicable statutory requirements, including explicit consent and appropriate safeguards where section 49(1) applies. Record the evidence and inform affected people transparently.

## 9. Security and incident readiness

Maintain evidence for:
- RLS and least-privilege access reviews.
- Private storage for identity, exact-address and job-evidence files.
- Short-lived signed URLs and access logging.
- Encryption in transit and at rest where supported.
- MFA and secure administrator account practices.
- Backups, restoration testing and business continuity.
- Staff/contributor confidentiality and access termination.
- Vulnerability review and patching.
- Incident triage, evidence preservation and regulator/data-subject notification decisions.

Prepare an incident playbook with roles, escalation contacts, a breach register, vendor notification procedure and a decision log. Apply the statutory notification periods to qualifying incidents; do not assume every security alert is automatically a notifiable breach.

## 10. Training and accountability

Before access is granted, train staff, contributors and providers on:
- Purpose limitation and minimum necessary access.
- No sharing or forwarding landlord/customer private contacts.
- Secure handling of IDs, vehicle documents, addresses and photos.
- Phishing, account security and device loss.
- Reporting suspected disclosure, loss or misuse immediately.
- Confidentiality and consequences of misuse.

Keep training acknowledgements, access approvals, policy versions, risk decisions and periodic review records.

## 11. Registration decision — do not assume the small-entity exemption

ODPC's published FAQ describes an exemption threshold for some small entities but also identifies categories that remain mandatorily registrable regardless of turnover or headcount. KAA NAMI's rental/property and moving/transport activities need a specific classification against the current Regulations and ODPC guidance. Do not assume that low revenue or few employees creates an exemption.

Before applying, confirm:
- Exact BRS-registered applicant legal name and contact details.
- Whether KAA NAMI is a controller, processor or both for each activity.
- Which registration category/categories apply.
- Whether separate controller and processor applications/fees are required.
- Required documents, fee tier and renewal timing.
- Whether a DPO is required or advisable.

Official ODPC sources:
- Registration FAQs: https://www.odpc.go.ke/faqs/
- Data Protection Compliance: https://www.odpc.go.ke/data-protection-compliance/index.html
- Data Protection Act and Regulations: https://odpc.go.ke/data-protection-laws-kenya/
- Data subject rights: https://odpc.go.ke/rights-of-a-data-subject/

## 12. Owner/legal questions to resolve

- What is the exact registered legal entity and address?
- Is KAA NAMI the controller for rental and moving workflows, and is it also a processor for any partner?
- Which ODPC registration categories apply to the combined rental and transport model?
- Is a DPO required for the actual processing profile?
- Which activities require a DPIA, and should ODPC be consulted?
- What lawful bases apply to each data category and sharing step?
- Which data are sensitive personal data under the Act, and what additional conditions apply?
- Which production hosting/vendor countries and safeguards will be used?
- What retention periods apply to ID, payment, tax, dispute and safety records?
- What contractual clauses and notices are needed for contributors, estate-agent partners, providers and processors?

## 13. Readiness gate

This preparation pack is complete only when the owner and Kenyan counsel have validated the data inventory, roles, lawful bases, DPIA decision, retention schedule, vendor/transfer register, rights process, incident plan and registration category. Publication, live data collection and launch remain separate approval gates.
