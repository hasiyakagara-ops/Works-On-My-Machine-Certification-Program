# Works-On-My-Machine-Certification-Program

> Official diploma for when your code is perfect locally but burns in production.

## 🎓 Overview

The Works-On-My-Machine-Certification-Program is a blockchain-based certification system built on Stacks that humorously immortalizes one of the most relatable developer experiences: code that runs flawlessly on your local machine but mysteriously fails in production.

This project leverages Clarity smart contracts to track and certify developers' journeys through common deployment struggles, from environment variable mishaps to containerization battles.

## 🏗️ Architecture

The system consists of two interconnected smart contracts that work together to provide a complete certification experience:

### 1. Environment Variable Scavenger Hunt Contract
A gamified tracking system that records the hours developers spend discovering which random `.env` values they forgot to deploy. This contract manages:
- Time tracking for environment variable debugging sessions
- Hunt completion status and achievements
- Developer progress and statistics
- Reward distribution for completing challenges

### 2. Dockerization Desperation Timeline Contract
Maps the classic developer journey from "containers are overkill" to "FINE I'LL LEARN KUBERNETES". This contract tracks:
- Developer journey stages and milestones
- Desperation level progression
- Timeline events and transitions
- Container adoption patterns

## 🎯 Key Features

- **Blockchain-based Certification**: Immutable proof of your struggles
- **Time Tracking**: Record every minute spent chasing missing env vars
- **Journey Mapping**: Document your transformation from Docker skeptic to Kubernetes convert
- **Achievement System**: Earn recognition for common developer pain points
- **Community Recognition**: Share your certifications with fellow developers

## 🚀 Getting Started

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) - Clarity runtime packaged as a CLI
- [Node.js](https://nodejs.org/) - JavaScript runtime
- Git

### Installation

1. Clone the repository:
```bash
git clone https://github.com/hasiyakagara-ops/Works-On-My-Machine-Certification-Program.git
cd Works-On-My-Machine-Certification-Program
```

2. Install dependencies:
```bash
npm install
```

3. Run tests:
```bash
npm test
```

4. Check contract syntax:
```bash
clarinet check
```

## 📦 Project Structure

```
Works-On-My-Machine-Certification-Program/
├── contracts/
│   ├── environment-variable-scavenger-hunt.clar
│   └── dockerization-desperation-timeline.clar
├── tests/
│   ├── environment-variable-scavenger-hunt.test.ts
│   └── dockerization-desperation-timeline.test.ts
├── settings/
│   ├── Devnet.toml
│   ├── Testnet.toml
│   └── Mainnet.toml
├── Clarinet.toml
├── package.json
└── README.md
```

## 🔧 Usage

### Starting a Scavenger Hunt

Track your environment variable debugging sessions by initiating a hunt with the contract. Each session records:
- Start time
- Variables discovered
- Resolution time
- Frustration level

### Documenting Your Dockerization Journey

Chronicle your container adoption story through distinct phases:
1. **Denial**: "We don't need containers"
2. **Bargaining**: "Maybe just Docker?"
3. **Acceptance**: "Kubernetes it is"

## 🧪 Testing

Run the test suite to verify contract functionality:

```bash
npm test
```

Run clarinet check to validate syntax:

```bash
clarinet check
```

## 🤝 Contributing

Contributions are welcome! Whether you've experienced the pain of production deployments or have ideas for new certification tracks, feel free to:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/new-certification`)
3. Commit your changes (`git commit -m 'Add new certification track'`)
4. Push to the branch (`git push origin feature/new-certification`)
5. Open a Pull Request

## 📝 License

This project is open source and available under the MIT License.

## 🎭 Disclaimer

This project is built with humor and empathy for developers everywhere. We've all been there - the production server that refuses to cooperate, the missing environment variable that takes hours to find, the Docker resistance that eventually crumbles.

Remember: If your code works on your machine, you're already halfway there. 

## 🔗 Resources

- [Clarity Language Documentation](https://docs.stacks.co/clarity/)
- [Stacks Blockchain](https://www.stacks.co/)
- [Clarinet Documentation](https://docs.hiro.so/clarinet/)

## 👥 Authors

- **hasiyakagara-ops** - Initial work

## 🙏 Acknowledgments

- To every developer who's ever said "but it works on my machine"
- To all the environment variables lost in production
- To the brave souls who learned Kubernetes the hard way

---

*Built with Clarity, powered by Stacks, certified by experience.* 🚀
