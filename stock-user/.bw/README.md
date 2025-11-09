Bitwarden helpers for automation

Files in this folder:
- .bw/                         -- hidden folder containing the example creds (.bw/.bw_api_credentials.example)

Quick setup
1. Copy the example to the hidden .bw folder in your home and edit with your client id/secret:
   mkdir -p ~/.bw
   cp stock-user/bitwarden/.bw/.bw_api_credentials.example ~/.bw/.bw_api_credentials
   chmod 600 ~/.bw/.bw_api_credentials

2. Install the helper to a directory on your PATH (optional). The login helper lives in `stock-user/scripts/` now:
   mkdir -p ~/bin
   cp stock-user/scripts/bw-apilogin.sh ~/bin/
   chmod 700 ~/bin/bw-apilogin.sh

3. Run the helper and load the session into your shell:
   bw-apilogin
   eval "$(cat ~/.bw/.bw_session_env)"

4. Verify access:
   bw status --session "$BW_SESSION" | jq .

Security notes
- Do not commit real credentials to the repo. Keep `~/.bw/.bw_api_credentials` and `~/.bw/.bw_session_env` chmod 600.
- For CI, store BW_CLIENTID and BW_CLIENTSECRET in the runner's secret store and run the equivalent login steps inside the job.
