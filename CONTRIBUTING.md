# Contributing to HashiCorp Vault POC - Data Lifecycle Management

Thank you for your interest in contributing to this project! This document provides guidelines and information for contributors.

## 🤝 Code of Conduct

This project adheres to a code of conduct that we expect all contributors to follow:

- **Be respectful**: Treat everyone with respect and consideration
- **Be collaborative**: Work together towards common goals
- **Be inclusive**: Welcome newcomers and different perspectives
- **Be constructive**: Provide helpful feedback and suggestions

## 🚀 Getting Started

### Prerequisites

- HashiCorp Vault v1.15+
- Git
- GitHub account
- Basic understanding of secret management concepts

### Development Setup

1. **Fork the repository**
   ```bash
   # Click the "Fork" button on GitHub
   ```

2. **Clone your fork**
   ```bash
   git clone https://github.com/YOUR_USERNAME/vault-data-lifecycle-poc.git
   cd vault-data-lifecycle-poc
   ```

3. **Add upstream remote**
   ```bash
   git remote add upstream https://github.com/JeevaByte/vault-data-lifecycle-poc.git
   ```

4. **Create a development branch**
   ```bash
   git checkout -b feature/your-feature-name
   ```

## 📝 How to Contribute

### 🐛 Reporting Bugs

Before creating bug reports, please check existing issues to avoid duplicates. When you create a bug report, include as many details as possible:

**Use the bug report template:**
- **Description**: Clear and concise description of the bug
- **Steps to Reproduce**: Numbered steps to reproduce the behavior
- **Expected Behavior**: What you expected to happen
- **Actual Behavior**: What actually happened
- **Environment**: OS, Vault version, configuration details
- **Logs**: Relevant error messages or log outputs

### 💡 Suggesting Enhancements

Enhancement suggestions are welcome! Please include:

- **Use Case**: Why this enhancement would be useful
- **Proposed Solution**: Detailed description of the feature
- **Alternative Solutions**: Other approaches you've considered
- **Implementation Details**: Technical considerations if applicable

### 🔧 Code Contributions

#### Areas for Contribution

1. **Scripts & Automation**
   - Platform-specific setup scripts (Linux, macOS, Windows)
   - Additional monitoring and alerting scripts
   - Backup and recovery automation

2. **Documentation**
   - Tutorial improvements
   - Additional use case examples
   - Troubleshooting guides
   - Best practice documentation

3. **Vault Configurations**
   - Additional secret engines
   - Policy templates
   - Integration examples

4. **Security Enhancements**
   - Additional authentication methods
   - Enhanced audit configurations
   - Security hardening guides

#### Development Guidelines

1. **Code Style**
   - Use consistent indentation (2 spaces for HCL, 4 for shell scripts)
   - Include descriptive comments
   - Follow HashiCorp configuration conventions
   - Use meaningful variable and function names

2. **Shell Scripts**
   ```bash
   #!/bin/bash
   # Script description
   # Author: Your Name
   # Date: YYYY-MM-DD
   
   set -euo pipefail  # Fail on errors, undefined vars, pipe failures
   
   # Use descriptive variable names
   VAULT_ADDR="${VAULT_ADDR:-http://127.0.0.1:8200}"
   
   # Include error handling
   if ! command -v vault &> /dev/null; then
       echo "Error: Vault CLI not found"
       exit 1
   fi
   ```

3. **HCL Configuration**
   ```hcl
   # Policy description
   # Purpose: Brief explanation of what this policy enables
   
   path "secret/data/example/*" {
     capabilities = ["create", "read", "update", "delete", "list"]
   }
   ```

4. **Documentation**
   - Use clear, concise language
   - Include code examples
   - Provide both conceptual and practical information
   - Update table of contents when adding new sections

#### Testing

Before submitting changes:

1. **Test your changes**
   ```bash
   # Run setup scripts
   ./setup-complete-poc.bat  # Windows
   ./setup-complete-poc.sh   # Linux/macOS
   
   # Verify functionality
   vault login -method=github token=YOUR_TOKEN
   vault write ssh/sign/my-role public_key=@~/.ssh/id_rsa.pub
   ```

2. **Validate configurations**
   ```bash
   # Check HCL syntax
   vault policy fmt policies/your-policy.hcl
   
   # Validate policy
   vault policy write test-policy policies/your-policy.hcl
   vault policy delete test-policy
   ```

3. **Test documentation**
   - Verify all links work
   - Check code examples execute correctly
   - Ensure instructions are clear and complete

## 📋 Pull Request Process

### Before Submitting

- [ ] Code follows the style guidelines
- [ ] Self-review of changes completed
- [ ] Documentation updated if needed
- [ ] Tests pass locally
- [ ] Commit messages are descriptive

### Pull Request Template

```markdown
## Description
Brief description of changes

## Type of Change
- [ ] Bug fix
- [ ] New feature
- [ ] Documentation update
- [ ] Configuration improvement
- [ ] Script enhancement

## Testing
- [ ] Tested on Windows
- [ ] Tested on Linux/macOS
- [ ] Vault functionality verified
- [ ] Documentation reviewed

## Checklist
- [ ] Code follows style guidelines
- [ ] Self-review completed
- [ ] Documentation updated
- [ ] Tests pass
```

### Review Process

1. **Automated Checks**: GitHub Actions will run basic validation
2. **Peer Review**: At least one maintainer will review the PR
3. **Testing**: Changes will be tested in a clean environment
4. **Approval**: Once approved, changes will be merged

## 🏷️ Issue Labels

- `bug`: Something isn't working
- `enhancement`: New feature or request
- `documentation`: Improvements or additions to docs
- `good first issue`: Good for newcomers
- `help wanted`: Extra attention is needed
- `security`: Security-related improvements
- `platform:windows`: Windows-specific
- `platform:linux`: Linux-specific
- `platform:macos`: macOS-specific

## 📚 Resources

### Learning Resources
- [HashiCorp Vault Documentation](https://www.vaultproject.io/docs)
- [Vault Best Practices](https://learn.hashicorp.com/vault)
- [GitHub Authentication](https://docs.github.com/en/authentication)

### Development Tools
- [Vault CLI](https://www.vaultproject.io/docs/commands)
- [HCL Configuration Language](https://github.com/hashicorp/hcl)
- [Vault Policy Guide](https://learn.hashicorp.com/tutorials/vault/policies)

## 🎯 Project Roadmap

### Short Term (Next Release)
- [ ] Kubernetes integration examples
- [ ] CI/CD pipeline templates
- [ ] Additional database support
- [ ] Enhanced monitoring dashboards

### Medium Term
- [ ] Cloud provider integrations (AWS, Azure, GCP)
- [ ] Advanced PKI configurations
- [ ] Terraform automation modules
- [ ] Performance optimization guides

### Long Term
- [ ] Multi-cloud deployment patterns
- [ ] Zero-trust architecture examples
- [ ] Advanced compliance frameworks
- [ ] Enterprise feature demonstrations

## 🙋 Questions?

If you have questions about contributing:

1. **Check existing documentation** in the `documentation/` folder
2. **Search existing issues** for similar questions
3. **Start a discussion** on GitHub Discussions
4. **Contact maintainers** through GitHub issues

## 🎉 Recognition

Contributors will be recognized in:
- README.md contributors section
- Release notes for significant contributions
- Special thanks for first-time contributors

Thank you for helping make this project better! 🚀
