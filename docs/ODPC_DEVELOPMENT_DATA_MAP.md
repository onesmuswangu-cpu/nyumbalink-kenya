# KAA NAMI — development schema data map

**INTERNAL COMPLIANCE WORKING NOTE — DEVELOPMENT PROJECT ONLY**

This appendix records a schema-level inventory from the separate development Supabase project `kpprdsdurtsvdcwrlesi`, inspected on 3 December 2026. It records column names and likely data classes, not actual user records. It is not a legal determination, full code audit, production inventory or approval to collect live data.

No production Supabase project was queried or changed. No row contents or personal values were retrieved for this inventory.

## 1. Rental marketplace data groups

| Development table | Fields indicating personal / operational data | Initial handling classification |
|---|---|---|
| `profiles` | `full_name`, `phone`, `role`, account UUID | Account/contact data; restrict to account owner and authorised staff |
| `house_requests` | `customer_id`, `preferred_location`, `budget`, `property_type`, `move_in_date`, `requirements` | Renter preferences and location; contributor access should be minimum necessary |
| `contributor_applications` | `user_id`, `full_name`, `phone`, `counties`, `areas`, `experience`, review fields | Applicant identity/contact and work history; applicant/admin access |
| `contributor_request_claims` | `house_request_id`, `contributor_id`, claim status/timestamps | Assignment and activity metadata; prevent cross-contributor disclosure |
| `house_leads` | `submitted_by`, property location/rent, `landlord_name`, `landlord_phone`, `permission_confirmed`, notes | Landlord contact and property lead; landlord phone must remain private |
| `properties` | submitter, description, county/town/neighbourhood, rent, photos/video paths, availability and permission fields | Property and media information; approved public fields only through controlled listing view |
| `property_private_contacts` | `contact_name`, `contact_phone`, `permission_method`, submitter | Private landlord/agent contact; never expose in public listing responses |
| `tenant_service_payments` | fee, currency, status, provider, provider reference, paid/verified timestamps and actor IDs | Transaction metadata; no live payments are configured |

## 2. Move Me Home data groups

| Development table | Fields indicating personal / operational data | Initial handling classification |
|---|---|---|
| `move_requests` | customer ID, pickup/destination county/town/area, date/time, belongings description, item count, floors/lifts, photo paths, notes | Household movement and location context; minimise details shown before booking |
| `move_request_private_locations` | pickup/destination street addresses and landmarks, contact phone, customer ID | Highly restricted exact-location/contact data; access only at approved workflow stage |
| `move_provider_verification` | legal name, phone, email, ID/business/insurance document paths, insurance expiry, reviewer notes | Restricted identity and verification records; private storage and short-lived reviewer access |
| `move_provider_staff` | staff name, phone, role, ID and driver-licence document paths | Restricted staff identity/licensing records |
| `move_evidence` | booking ID, uploader, evidence phase, storage path, notes | Photos/evidence may reveal people, homes and possessions; booking-scoped access |
| `move_messages` | booking ID, sender ID, message body, timestamp | Private communications; booking participants and authorised support only |
| `move_bookings` | customer/provider IDs, total price, commission/provider amount, payment/booking/payout status | Contract, transaction and performance records |
| `move_disputes` | opener, category, description, resolution notes, reviewer IDs | Complaint/dispute records; restricted support and legal access |
| `move_refund_records` | customer, booking, amount, refund status/reference and processing actor | Financial records; restricted finance/admin access |
| `move_reviews` | reviewer/reviewee IDs, ratings, text and moderation status | User-generated reputation data; moderation and retention rules needed |

This list is a focused subset of the development schema, not a complete list of all tables. Before ODPC submission, extend it to every table, storage bucket, auth field, log, analytics event and external service actually used.

## 3. Development storage controls already observed

The separate development project has five private storage buckets:
- `property-media`
- `property-video`
- `move-request-photos`
- `move-job-evidence`
- `move-provider-private`

The prior development storage audit found object-level RLS and role/workflow-scoped access policies, with signed URLs used by the frontend for selected private media. However, the development storage buckets currently contain zero objects. Therefore real upload, rendering, cross-account denial, signed-link expiry and deletion/retention behaviour have not been end-to-end tested.

A known interface gap remains: assigned paid providers' request-photo access is not yet rendered in provider request cards. Do not broaden access to solve this; implement only after the intended workflow is confirmed and test least privilege.

## 4. Important assessment gaps

1. **No full production inventory:** production schema, hosting, vendors and live settings have not been inspected and must not be inferred from this development project.
2. **No actual row review:** this is a column-name inventory only; it deliberately avoids reading customer/provider records.
3. **No complete vendor register:** identify actual email, SMS, analytics, CDN, support, payment and subprocessors and their processing countries.
4. **No retention schedule:** each data group needs an owner-approved purpose-based retention period, deletion trigger and backup expiry.
5. **No lawful-basis mapping:** legal counsel must confirm the basis and notices for each purpose, including identity verification, property data, precise location, contributor sharing and disputes.
6. **No DPIA conclusion:** complete and sign a documented screening; conduct a DPIA before processing likely to create high risk.
7. **No ODPC registration determination:** obtain confirmation of the appropriate controller/processor registration categories and any DPO requirement.
8. **No live data or payment test:** use synthetic records only in development; no customer funds, real IDs or production records.

## 5. Required next controls

- Maintain a field-level register with table/field, purpose, data subject, sensitivity, lawful basis, recipients, storage country, retention, deletion and access owner.
- Verify that each frontend query uses only the intended safe view or minimum necessary columns.
- Verify private-contact, exact-address, ID-document and evidence access with separate test accounts and synthetic files.
- Add deletion/retention jobs only after approved periods and legal holds are defined.
- Add a vendor/subprocessor and cross-border transfer register, then validate it against contracts and actual dashboard settings.
- Keep the public privacy notice and terms unpublished until legal review and the correct registered entity details are available.

## 6. Source and scope note

The schema observations are from read-only SQL against the development project on 3 December 2026. This work did not alter tables, policies, storage, auth settings, website code or production services. It is an internal engineering aid for the ODPC preparation pack.
