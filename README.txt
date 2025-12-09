PortEcho - Zero-Noise Traffic Monitor

PortEcho is a lightweight, real-time inbound and outbound connection monitor
designed to catch suspicious activity at the exact moment it touches your system.
Unlike packet capture tools like tshark, PortEcho logs only FIRST-SEEN inbound
and outbound connections, making it a razor-sharp anomaly detector with
zero noise and maximum signal clarity.

The included script, portecho.sh, monitors:
- Inbound connections.
- Outbound connections.
- First-time IP + port pairs.
- Severity classification.
- Real-time colored console table output.
- Full logging to portecho.txt.

Features
- Zero-noise event model (alerts only on new, never-before-seen connections).
- Detects early recon, probing, and knock-based attacks instantly.
- Lateral movement detection via unfamiliar internal IPs.
- Outbound anomaly detection (beacons, C2 attempts, pivots).
- Severity tagging (LOW, MEDIUM, HIGH).
- Continuous monitoring loop.
- Logs all events to portecho.txt with table headers
- Designed as a defensive tripwire tool for situational awareness.

Files
- portecho.sh     : The main monitoring script
- portecho.txt    : Auto-generated log file containing all events
- README_portecho : This documentation file

Usage
Run the script with: sudo bash portecho.sh

Make sure the script is executable: chmod +x portecho.sh

To view live updates:
    tail -f portecho.txt

How It Works
PortEcho uses system socket inspection (ss or netstat) to detect active TCP
connections. When a new inbound or outbound connection is observed, PortEcho:

1. Classifies its direction (INBOUND or OUTBOUND).
2. Assigns a severity rating based on the destination port.
3. Prints a colorized table row to the terminal.
4. Writes a clean-text row to portecho.txt.
5. Ensures each unique event only appears once.

This makes PortEcho ideal for:
- Spotting scanners.
- Identifying brute-force activity.
- Detecting stealthy probing.
- Revealing unexpected outbound traffic.
- Observing pivot attempts in real time.

Legal Disclaimer
PortEcho is provided for defensive cybersecurity purposes only.
You may use it solely on systems you own or are explicitly authorized to monitor.  
Unauthorized monitoring of networks, systems, or users may violate local, state,  
federal, or international laws.

The author and contributors assume **no liability** for improper, illegal, or  
malicious use of this tool. By using PortEcho, you agree that you alone are  
responsible for compliance with all applicable laws and regulations.