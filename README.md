# Bluetti Powerstation Monitoring with RRDTool

Monitor your Bluetti powerstation using [`bluetti-bt-lib`](https://pypi.org/project/bluetti-bt-lib/) and visualize data with [RRDTool](https://github.com/oetiker/rrdtool-1.x).

---

## Prerequisite

### Install the Python library:

```bash
pip install bluetti-bt-lib

### Detect Powerstation MAC Address
``` bluetti-discovery.exe --scan

### Setup RRDTool
Download RRDTool from oetiker/rrdtool-1.x.
Extract rrdtool.exe into a directory named rrdtool

## Run
.\epm.ps1 -mac <YOUR_MAC> -model <YOUR_MODEL>