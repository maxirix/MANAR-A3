# MANAR A3

## Reproducing the Wazuh baseline

The pilot used one Ubuntu 22.04 amd64 endpoint with Wazuh agent 4.14.10 and a managed Wazuh manager 4.14.11. The setup script and environment specification are recorded at commit `90ef7f3`. The independent-source reference manifest was fixed before the initial queries at `dcda43f1cb4af32c8b220292f817dfbde271c237`. The controlled result register is at `acef38df2842cc85db5275770b118b7c5987945d`.

Read the setup specification and installer before enrolling an authorized lab endpoint. Match the endpoint identifier and full package release in native inventory, then apply the frozen per-case queries. Save the complete response even for zero matches. Compare against the vendor reference and run the retrieval control in the same session.

The four registered queries each returned zero records in two retrievals. The separate LXD retrieval control returned one. The second read queried the same retained tenant state. Independent clean-host reproduction and student adjudication remain open.

## Verifying the accompanying course archive

From the extracted archive root run `python3 -B verify_run.py original`, `python3 -B review_native.py`, and `python3 -B test_verify.py`. See the archive README for the artifact index and the distinction between offline replay and operational reproduction.
