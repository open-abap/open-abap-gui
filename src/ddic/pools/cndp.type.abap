TYPE-POOL cndp.

* Lifetime of data published through the Data Provider, passed to
* DP_CREATE_URL and DP_PUBLISH_WWW_URL.
CONSTANTS cndp_lifetime_transaction TYPE c LENGTH 1 VALUE 'T'.

* Subtype for binary data of unknown format, passed to DP_CREATE_URL.
CONSTANTS cndp_sap_tab_unknown TYPE c LENGTH 9 VALUE 'X-UNKNOWN'.

TYPES cndp_url TYPE c LENGTH 256.
