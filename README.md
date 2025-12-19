**Project Overview**
- **Name**: load /etc/passwd file to a Dockerized mysql database [project](https://github.com/Aminsfwt/bash/blob/main/project.sh)
- After finishing linux course from big data with Ahmed Samy [course](https://youtu.be/gojeTqXdBH0?si=DqE3IEwOpGpwDc17)
  
**Objective**
- **Goal**: Provide a single Bash script that prepares Docker, runs a MySQL container, and imports user account data from `/etc/passwd` into a MySQL table for inspection or downstream processing.

**Explanation**
- **What it does**: The `project.sh` script checks for Docker and installs it (using `curl` + `get.docker.com`) if missing, ensures the Docker service is running, starts a MySQL container named `mysql-db`, waits until the MySQL server accepts connections, creates a database `namesdb` and a table `passwd`, then reads the host's `/etc/passwd` and inserts each entry into the MySQL table.
- **How it works**: The script uses `cut` to extract fields from `/etc/passwd`, builds arrays of username, uid, gid, comments, home directory, and default shell, then loops to insert rows into the MySQL table via `docker exec` and the container's `mysql` client.

**Tools Used / Requirements**
- **OS**: Linux (script uses `apt` so Debian/Ubuntu-like systems are expected)
- **Shell**: Bash
- **System tools**: `curl`, `systemctl`, `apt` (for installing `curl`/Docker if needed)
- **Container runtime**: `docker` (script installs Docker if missing)
- **Database**: MySQL (runs in a Docker container `mysql:latest`)

**Usage / Run**
- Ensure you're on a compatible Linux host and have sudo privileges.
- Run:

```bash
sudo bash final_project/project.sh
```

- The script will:
  - Install Docker if absent
  - Start and enable the Docker service
  - Remove any running MySQL container based on the `mysql` image
  - Start a new MySQL container named `mysql-db`
  - Create `namesdb` and the `passwd` table and insert rows from `/etc/passwd`

**Notes & Caveats**
- The script assumes `apt` package manager (Debian/Ubuntu). Modify the install steps for other distros.
- The script uses `sudo` for operations requiring root; run with an account that can use `sudo`.
- Data inserted comes from the host's `/etc/passwd`. No filtering is applied—sensitive entries may be included.
- Table schema is simple; adjust column sizes/types if you expect longer fields.
  
**Final Result**
  ![](https://github.com/Aminsfwt/bash/blob/main/result.png)
  
**Next steps / Improvements**
- Add filtering to exclude system accounts or limit UID ranges.
- Add command-line flags to control behavior (skip Docker install, custom MySQL password, target DB name).
- Add idempotent upsert logic instead of blind inserts to avoid duplicates on repeated runs.

**License / Attribution**
- Minimal example script for demonstration and learning; use and adapt as needed.
