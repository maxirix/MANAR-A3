# MANAR A3 — Reproducing the Wazuh baseline

KAUST CS299, Project 10. Use the installer in this checkout for the AWS Jammy setup. Use the evidence ZIP embedded in the submitted report to reproduce the recorded counts offline. The public repository contains the setup and case definitions. The examiner receives the lab records with the course submission.

## Replay the submitted results

1. Open the PDF attachments panel and save `MANAR_A3_Reproduction.zip`. The same archive is embedded in the Word report.
2. Clone this repository (or download its source). On Debian or Ubuntu, use Bash, Python 3.8 or later, Git, dpkg, GNU coreutils and unzip. No Wazuh login, cloud resources or root privileges are required for this replay.
3. From the repository root, run the following command with the path to the saved ZIP.

```sh
bash verify-submission.sh /path/to/MANAR_A3_Reproduction.zip
```

The verifier checks the submitted ZIP digest and its file manifest, compares this checkout's installer with the one tested in the lab, then replays the retained queries, release judgments and Noble export checks. It prints the four AWS cases and the separate retrieval control. A successful run ends with `PASS: submitted evidence replayed`. The archive is unpacked into a temporary directory and removed on exit.

| Case | Evidence to inspect | Expected replay of the recorded observation |
| --- | --- | --- |
| AWS CTRL-01 and CTRL-02 | Frozen LXD release judgments and two case-specific Wazuh searches | Both releases fell within the respective vendor ranges. Each search returned zero rows. The cause remains unresolved. |
| AWS CTRL-03 and CTRL-04 | Frozen OpenSSL release judgments and two case-specific Wazuh searches | The installed Jammy build met both fixed thresholds. Each recorded search returned zero rows. |
| AWS RETRIEVAL | Known LXD finding on the same endpoint | One row, counted separately from the four primary cases. |
| VirtualBox OpenJPEG | Local package readback, vendor threshold and subsequent dashboard captures | The Noble package moved from revision .4 to .5. The first manager refresh containing .5 is undated. |
| VirtualBox FFmpeg (E01) | Original Wazuh JSON and CSV for CVE-2024-35368 | Two exports of the same finding. |

Use `register/executed-and-reported-cases.csv` inside the archive for case-to-artifact paths, and `register/planned-and-unresolved.csv` for outstanding checks. The full Trivy before/after JSON exports were unavailable for independent replay. The two environments each used agent 001. Identify the environment and endpoint together when reading records.

## Set up an authorized Jammy endpoint

The AWS baseline used an Ubuntu 22.04.5 amd64 endpoint, Wazuh agent 4.14.10-1, and managed Wazuh manager 4.14.11. Start with a clean, dedicated Jammy amd64 endpoint and an authorized manager reachable from it. Installation requires root, Bash, curl, GnuPG, apt, dpkg, systemd, access to the Wazuh package repository and a valid agent enrollment credential. Use a unique endpoint name. Enter the credential at the hidden prompt.

```sh
sudo env WAZUH_MANAGER='<manager-hostname>' WAZUH_AGENT_NAME='<unique-lab-name>' bash ./install-agent.sh
```

Verify the installed version with `dpkg-query -W wazuh-agent` and service health with `systemctl is-active wazuh-agent`. Verify enrollment separately by locating the active named endpoint in the manager. Match a local full package revision to that endpoint's Wazuh inventory before running the frozen filters. [Baseline procedure](baseline-run.md) · [Four primary cases and filters](reference-freeze.json) · [Observed rows](observed-results.tsv)

The installer at `dd111370a5f4209752a8cf177b207ab770d2db4d` fixed APT access to the public signing keyring. A clean-host retest installed the pinned agent and started its service. Enrollment against a live manager was recorded on the original AWS endpoint. The separate clean-host retest used a local target and did not demonstrate fresh tenant enrollment. Feed changes and newer endpoint images can change subsequent observations. Offline replay checks the historical evidence.

## Historical revisions

The original setup is at `90ef7f3`, the prospective reference freeze at `dcda43f`, and the recorded results at `acef38d`. [Offline fixture examples](fixture-results.tsv) use synthetic revisions and are outside the four observed cases. The edition of the report accompanying this repository records the Git branches as they stood at the time of the experiment.
