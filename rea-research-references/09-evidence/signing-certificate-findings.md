# APK Signing Certificate Findings

**Date:** 2026-12-15  
**Evidence:** E-MAN-001..E-MAN-004 (package manifest analysis); REA `inspect-apk-signature` on each base APK (`09-evidence/raw/<ref-id>/apk-signature.json`)  
**Method:** REA APK signature reader (not an independent trusted-publisher verification)

All four applications were signed with the same v1 (JAR), v2 and v3 schemes, and, in each case, the subject and issuer of the v1/v2/v3 signer certificates are identical. This is a useful consistency signal, but does not prove publisher authenticity.

| Ref | App | Scheme | Certificate Subject / Issuer |
|---|---|---|---|
| SHP-BUYER | `com.shopee.id` 3.87.12 | v1, v2, v3 | `C=SG\nST=Singapore\nL=Singapore\nO=Garena Online Pvt. Ltd.\nOU=Android Team\nCN=Amulya Khare` |
| SHP-SELLER | `com.shopee.shopeeseller` 3.62.74 | v1, v2, v3 | `C=SG\nST=Singapore\nL=Singapore\nO=Garena Online Pvt. Ltd.\nOU=Android Team\nCN=Amulya Khare` |
| TKP-BUYER | `com.tokopedia.tkpd` 45.4.5 | v1, v2, v3 | `C=ID\nST=Jakarta\nL=Jakarta\nO=Tokopedia\nOU=IT\nCN=Tokopedia` |
| TKP-SELLER | `com.tiktokshop.seller` 11.3.1 | v1, v2, v3 | `C=CN\nST=Beijing\nL=Beijing\nO=ByteDance\nOU=ByteDance\nCN=Micro Cao` |

**Note for Lokara analysis:** The Shopee buyer and seller certificates are identical (both Garena Online Pvt. Ltd., Singapore), consistent with a single publisher (Garena, which operates Shopee) signing both apps. The Tokopedia buyer certificate is issued by Tokopedia itself. The TikTok Shop Seller Center certificate is issued by ByteDance.

**Limitation:** The subject CN/issuer CN do not confirm the legal identity of the publisher. No trusted-source comparison was performed. Publisher authenticity remains UNKNOWN.
