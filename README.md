# Rclone S3 Bucket Migrator

A simple and interactive bash script to migrate/copy S3 buckets between different storage providers using `rclone`. This tool is designed for high-performance transfers with optimized parameters, built-in error handling, and size verification.

## Features

- **Interactive Selection**: Automatically lists available buckets from the source remote and allows you to select specific buckets (comma-separated) or all buckets for migration.
- **High Performance**: Pre-configured with optimized `rclone` flags (`--transfers 32`, `--checkers 64`, `--s3-chunk-size 64M`, `--buffer-size 32M`) to speed up the transfer process.
- **Robustness**: 
  - Automatically retries transfers on errors.
  - Implements an explicit retry pass with reduced concurrency if the initial copy fails.
- **Logging**: Keeps detailed logs of every transfer in `/var/log/rclone_jobs`.
- **Verification**: Outputs the total size and object count of the source and destination buckets after the transfer to ensure data integrity.

## Prerequisites

- Linux or macOS environment with `bash`.
- [`rclone`](https://rclone.org/) installed and configured.
- Sufficient permissions to write to `/var/log/rclone_jobs/` (or update the `LOG_DIR` variable in the script).

## Setup & Configuration

1. **Configure Rclone**: Ensure you have configured your source and destination remotes in rclone. You can use the provided `rclone_sample.conf` as a template.
   ```bash
   # Example command to edit rclone config
   rclone config
   ```

2. **Update the Script Variables**: Open `bucket_input.sh` and update the following variables at the top of the file to match your `rclone.conf` remote names:
   ```bash
   SRC_REMOTE="r1" # Name of your source remote
   DST_REMOTE="r2" # Name of your destination remote
   ```

## Usage

1. Make the script executable:
   ```bash
   chmod +x bucket_input.sh
   ```

2. Run the script:
   ```bash
   sudo ./bucket_input.sh
   ```
   *(Note: `sudo` might be required depending on your permissions to write to `/var/log`)*

3. Follow the on-screen prompts:
   - The script will fetch and display a numbered list of available buckets.
   - Enter `0` to copy all buckets.
   - Enter specific numbers separated by commas (e.g., `1,3,4`) to copy only selected buckets.

## Author
This script can be freely used and modified to suit your migration needs.
