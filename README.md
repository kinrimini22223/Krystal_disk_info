# 💎 Krystal_disk_info

<img src="./Image.png" width="100%">

**Krystal_disk_info** is a minimalist, terminal-based storage health monitor for Linux, paying homage to the legendary **CrystalDiskInfo**.

Designed for enthusiasts who want to keep an eye on their **SSD/HDD** health, remaining life, and temperature with a single, clean command. The "K" in Krystal represents a dedication to the **KDE/Kubuntu** ecosystem.

## ✨ Features

- **📊 One-line Summary**: Instantly view Device, Model, Size, Filesystem, Mount Point, Status, Life, and Temperature in a unified table.
- **🚦 S.M.A.R.T. Status**: Visual "Good" (Green) or "Bad" (Red) indicators based on drive health.
- **🐧 KDE-Ready**: Named with a "K" to fit perfectly into your Kubuntu arsenal.
- **⚡ Minimalist**: Implemented as a lightweight, efficient Zsh function.

## 🛠️ Requirements

Ensure the following system packages are installed:

- `smartmontools` (provides `smartctl`)
- `util-linux` (provides `lsblk`)

## 🚀 Installation & Usage

Follow these steps to set up Krystal_disk_info on your system:

1. **Clone the repository**:
   Choose a directory (e.g., your home folder) and clone the repository:
   ```bash
   git clone https://github.com/yourusername/Krystal_disk_info.git ~/Krystal_disk_info
   ```

2. **Source the script**:
   Add the following line to your `~/.zshrc` (or `~/.bashrc`) to make the `dinfo` command available:
   ```zsh
   source ~/Krystal_disk_info/disk_info.zsh
   ```

3. **Reload your shell configuration**:
   ```bash
   source ~/.zshrc
   ```

4. **Usage**:
   Simply type the following command in your terminal:
   ```bash
   dinfo
   ```