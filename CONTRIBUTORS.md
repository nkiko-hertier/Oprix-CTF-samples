# Contributing to CTF Challenge Template

Thank you for your interest in contributing to the CTF Challenge Template! This document provides guidelines and instructions for contributors.

## Types of Contributions

### Documentation Improvements
- Fix typos or unclear explanations
- Add examples in new languages
- Improve setup or deployment instructions
- Add troubleshooting guides

### Code Improvements
- Bug fixes in sample challenges
- Performance optimizations
- Enhanced error handling
- New features or examples

### Challenge Examples
- Contribute new challenges in different languages
- Add advanced challenge patterns
- Share deployment experiences

## Getting Started

1. Fork the repository
2. Clone your fork: `git clone https://github.com/YOUR_USERNAME/ctf-challenge-template.git`
3. Create a branch: `git checkout -b feature/your-feature-name`
4. Make your changes
5. Test thoroughly
6. Commit with clear messages: `git commit -m "Description of changes"`
7. Push to your fork: `git push origin feature/your-feature-name`
8. Create a Pull Request

## Code Standards

### Python
- Follow PEP 8 style guide
- Use type hints where appropriate
- Include docstrings for functions
- Handle exceptions explicitly

### JavaScript/Node.js
- Use ES6+ syntax
- Follow Airbnb style guide
- Include JSDoc comments
- Handle promise rejections

### Documentation
- Use clear, concise language
- Include code examples
- Link to related documentation
- Test all provided examples

## Testing Requirements

Before submitting a PR:

1. **Code Tests**
   ```bash
   # Test your changes locally
   make build-all
   make test-all
   ```

2. **Documentation Tests**
   - Verify all links work
   - Test all code examples
   - Check for typos

3. **Docker Tests**
   ```bash
   docker build -t ctf-test challenge-xxx/
   docker run -it -e FLAG="test{flag}" -p PORT:PORT ctf-test
   ```

## Commit Message Guidelines

Write clear commit messages:

```
[Type] Brief description

Detailed explanation of the changes, why they were made,
and what problems they solve. Keep it concise but informative.

Fixes #123 (if applicable)
```

**Types:**
- `docs:` Documentation changes
- `feat:` New features or examples
- `fix:` Bug fixes
- `refactor:` Code improvements
- `test:` Test additions or improvements
- `chore:` Build, dependencies, or tooling

## PR Guidelines

- Keep PRs focused and reasonably sized
- Reference related issues
- Include description of changes
- Provide testing information
- Update documentation if needed

## Adding New Language Examples

If you want to add examples in a new language:

1. Create a new directory: `challenge-xxx-<language>/`
2. Include:
   - Main application file
   - Dockerfile with clear comments
   - requirements/dependencies file
   - README.md with usage instructions
3. Update `docs/LANGUAGE_EXAMPLES.md` with your example
4. Add test script in `tests/`
5. Test everything before submitting

Example structure:
```
challenge-xxx-go/
├── main.go
├── Dockerfile
├── go.mod
└── README.md
```

## Bug Reports

When reporting bugs:

1. Use the issue tracker
2. Include:
   - Clear description of the issue
   - Steps to reproduce
   - Expected vs. actual behavior
   - Environment information (OS, Docker version, etc.)
3. Provide error messages or logs
4. Suggest a fix if you have one

## Feature Requests

When requesting features:

1. Clearly describe the feature
2. Explain the use case
3. Provide examples if applicable
4. Consider implementation approach

## Code Review Process

All submissions go through code review:

1. Automated checks run (if configured)
2. Maintainers review the code
3. Feedback is provided
4. Updates may be requested
5. Approval and merge

## Licensing

By contributing, you agree that:
- Your contributions are licensed under the MIT License
- You have the right to submit the work
- Your work doesn't violate any existing licenses

## Community Guidelines

- Be respectful and inclusive
- Focus on the code, not the person
- Welcome diverse perspectives
- Help others learn and grow
- No harassment, discrimination, or hate speech

## Questions?

- Check [FAQ.md](docs/FAQ.md)
- Review existing documentation
- Search closed issues for similar questions
- Open a new discussion or issue

## Recognition

Contributors will be recognized in:
- CONTRIBUTORS.md (if they choose)
- Commit history
- Release notes

Thank you for contributing to make CTF challenge creation easier for everyone!
