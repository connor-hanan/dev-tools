# Dev Tools

A collection of development utilities and productivity tools designed for data engineers, DevOps practitioners, and remote developers. These tools solve common workflow pain points and enhance productivity during development sessions.

## Repo Structure

```bash
dev-tools/
   ├── PowerShell/
   │   └── DevMode/
   │       ├── DevMode.psm1
   │       ├── DevMode.psd1
   ├── README.md
   └── LICENSE
```

## 🛠️ Available Tools

### PowerShell Modules

#### [DevMode](./PowerShell/DevMode/)
**Power Management for Development Sessions**

Temporarily disables Windows sleep and hibernation during remote development work to prevent SSH connection interruptions and system wake-up issues.

- **Quick Commands:** `devon`, `devoff`, `devstatus`
- **Features:** Automatic settings backup/restore, admin privilege checking, comprehensive logging
- **Use Case:** Remote development, long-running processes, SSH sessions

```powershell
# Install and use
Import-Module .\PowerShell\DevMode\DevMode.psm1
devon      # Start development mode
devoff     # Restore power settings
```

## 🚀 Installation

### PowerShell Modules
```powershell
# Clone the repository
git clone https://github.com/yourusername/dev-tools.git
cd dev-tools

# Import specific modules
Import-Module .\PowerShell\DevMode\DevMode.psm1

# Or install to your PowerShell modules directory
$ModulePath = "$env:USERPROFILE\Documents\PowerShell\Modules\DevMode"
Copy-Item -Recurse .\PowerShell\DevMode $ModulePath
Import-Module DevMode
```

## 📋 Requirements

- **PowerShell 5.1+** (Windows PowerShell or PowerShell Core)
- **Administrator privileges** (for power management tools)
- **Windows 10/11** (for Windows-specific utilities)

## 🎯 Use Cases

### Data Engineering
- **Long-running ETL processes** - Keep systems awake during data pipeline execution
- **Remote database work** - Maintain SSH connections to database servers
- **Container development** - Prevent interruptions during Docker builds

### DevOps & Remote Development
- **SSH session management** - Avoid connection drops during remote work
- **Infrastructure management** - Maintain connections to cloud resources
- **Development environment setup** - Streamline repetitive configuration tasks

## 🛣️ Roadmap

### Planned Tools
- [ ] **Docker Development Kit** - Container management utilities
- [ ] **SSH Connection Manager** - Streamlined remote connection tools
- [ ] **Database Helper Scripts** - Quick database connection and query tools
- [ ] **AWS CLI Enhancements** - Simplified cloud resource management
- [ ] **Git Workflow Tools** - Enhanced version control productivity
- [ ] **Python Virtual Environment Manager** - Simplified environment management

### Cross-Platform Expansion
- [ ] **macOS/Linux equivalents** for power management
- [ ] **Shell script versions** of PowerShell utilities
- [ ] **Cross-platform configuration management**

## 🤝 Contributing

Contributions are welcome! If you have development tools that solve common productivity problems:

1. **Fork the repository**
2. **Create a feature branch** (`git checkout -b feature/new-tool`)
3. **Add your tool** with proper documentation
4. **Include usage examples** and requirements
5. **Submit a pull request**

### Tool Guidelines
- **Clear documentation** with usage examples
- **Error handling** and user-friendly messages
- **Cross-platform considerations** when possible
- **Professional code quality** with proper comments

## 📝 License

MIT License - see [LICENSE](LICENSE) file for details.

## 🏷️ Tags

`development-tools` `productivity` `powershell` `devops` `data-engineering` `remote-development` `automation` `utilities`

---

> **Note:** These tools are designed for development environments. Always review and test utilities before using in production systems.