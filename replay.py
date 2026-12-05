"""Fetch the study repository and invoke its replay inside Docker."""

import os
import shutil
import subprocess
import sys
from pathlib import Path
from tempfile import TemporaryDirectory
from urllib.parse import urlsplit
from urllib.request import urlopen
from zipfile import BadZipFile, ZipFile


REPLAY_SCRIPT = Path("experiment/scripts/review_replay.py")


def source_archive_url(url):
    parsed = urlsplit(url)
    if parsed.scheme != "https" or not parsed.hostname:
        raise ValueError("PETCLINIC_SOURCE_URL must be an HTTPS URL.")
    prefix, _, repo_id = parsed.path.strip("/").partition("/")
    if parsed.hostname == "anonymous.4open.science" and prefix == "r" and repo_id:
        return f"https://anonymous.4open.science/api/repo/{repo_id}/zip"
    return url


def download_source(url, work):
    archive = work / "source.zip"
    with urlopen(source_archive_url(url), timeout=60) as response, archive.open("wb") as target:
        shutil.copyfileobj(response, target)

    checkout = work / "source"
    with ZipFile(archive) as source:
        source.extractall(checkout)
    for candidate in (checkout, *checkout.iterdir()):
        if (candidate / REPLAY_SCRIPT).is_file():
            return candidate
    raise ValueError("The source snapshot does not contain experiment/scripts/review_replay.py. Update the repository snapshot.")


def main(mode, url, output):
    with TemporaryDirectory(prefix="petclinic-") as directory:
        work = Path(directory)
        if mode == "demo":
            evidence = work / "evidence"
            with ZipFile(Path(__file__).with_name("demo-evidence.zip")) as demo:
                demo.extractall(evidence)
        else:
            evidence = Path("/evidence")
            if not (evidence / "pair-20").is_dir():
                raise ValueError("Extract the recorded study evidence into the checkout's evidence directory.")

        source = download_source(url, work)
        return subprocess.call(
            [sys.executable, str(REPLAY_SCRIPT), mode, "--evidence", str(evidence), "--output", str(output)],
            cwd=source,
        )


if __name__ == "__main__":
    try:
        sys.exit(main(sys.argv[1], os.environ["PETCLINIC_SOURCE_URL"], Path("/output")))
    except (BadZipFile, OSError, ValueError) as error:
        sys.exit(str(error))
