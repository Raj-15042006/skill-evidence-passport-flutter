import '../models/education_stream_model.dart';
import '../models/skill_model.dart';

class EducationStreamsData {
  static const List<EducationStream> streams = [
    EducationStream(
      code: 'BTech-CSE',
      name: 'Computer Science & Engineering',
      category: 'Engineering',
      icon: 'computer',
      description: 'Core software engineering, distributed systems, algorithms, cloud architecture, and full-stack development.',
      coreDomains: ['Full-Stack Web', 'Distributed Systems', 'Cloud DevOps', 'Database Engineering', 'Algorithms & DS'],
      recommendedSkillIds: [
        'skill-react-18',
        'skill-typescript-5',
        'skill-docker-k8s',
        'software-node',
        'software-python',
        'database-engineering',
        'software-go',
        'cybersecurity-defense'
      ],
      curatedProjects: [
        ProjectShowcase(
          id: 'proj-cse-1',
          title: 'Distributed Telemetry & High-Throughput Analytics Engine',
          streamCode: 'BTech-CSE',
          streamName: 'Computer Science & Engineering',
          category: 'Capstone',
          description: 'Microservices telemetry ingestion pipeline handling 50k events/sec using Go, Kafka, Redis caching, and React 18 dashboard.',
          techStack: ['Go', 'Kafka', 'React 18', 'TypeScript', 'Docker', 'Redis', 'PostgreSQL'],
          githubUrl: 'https://github.com/alexrivera/distributed-telemetry-engine',
          liveUrl: 'https://telemetry-engine-demo.vercel.app',
          suggestedSkillIds: ['skill-react-18', 'skill-typescript-5', 'skill-docker-k8s', 'software-go'],
          suggestedSkillNames: ['React 18', 'TypeScript 5', 'Docker & Kubernetes', 'Golang Microservices'],
          difficulty: 'Capstone',
          learningOutcomes: [
            'Implemented Kafka distributed consumer groups with backpressure management.',
            'Built virtualized sub-50ms telemetry chart rendering on frontend.',
            'Configured multi-stage Docker deployment with Kubernetes horizontal pod autoscaling.'
          ],
        ),
        ProjectShowcase(
          id: 'proj-cse-2',
          title: 'Decentralized Identity & Verifiable Credentials Gateway',
          streamCode: 'BTech-CSE',
          streamName: 'Computer Science & Engineering',
          category: 'Industry Project',
          description: 'W3C Verifiable Credentials protocol implementation with ed25519 cryptographic signatures and tamper-evident SHA-256 audit ledger.',
          techStack: ['Node.js', 'TypeScript', 'Express', 'WebCrypto', 'Jest', 'PostgreSQL'],
          githubUrl: 'https://github.com/alexrivera/verifiable-credentials-gateway',
          liveUrl: 'https://credentials-gateway.fly.dev',
          suggestedSkillIds: ['software-typescript', 'software-node', 'cybersecurity-defense'],
          suggestedSkillNames: ['TypeScript 5', 'Node.js & Express', 'Cybersecurity & Governance'],
          difficulty: 'Advanced',
          learningOutcomes: [
            'Constructed Merkle tree proof generation for tamper verification.',
            'Achieved 100% test coverage on cryptographic signature verification modules.'
          ],
        ),
      ],
    ),
    EducationStream(
      code: 'BTech-AIML',
      name: 'Artificial Intelligence & Machine Learning',
      category: 'Engineering',
      icon: 'psychology',
      description: 'Deep learning architectures, Large Language Models, Retrieval-Augmented Generation (RAG), computer vision, and MLOps pipelines.',
      coreDomains: ['Generative AI', 'Deep Learning', 'Computer Vision', 'NLP', 'MLOps'],
      recommendedSkillIds: [
        'ai-ml-engineering',
        'skill-ml-python',
        'ai-computer-vision',
        'ai-nlp-transformers',
        'ai-mlops-airflow',
        'software-python'
      ],
      curatedProjects: [
        ProjectShowcase(
          id: 'proj-aiml-1',
          title: 'Multimodal Medical Radiology Report Generator with RAG',
          streamCode: 'BTech-AIML',
          streamName: 'Artificial Intelligence & Machine Learning',
          category: 'Capstone',
          description: 'End-to-end clinical diagnosis pipeline combining Vision Transformer (ViT) X-ray feature extraction with Llama-3 8B RAG for radiological reporting.',
          techStack: ['PyTorch', 'Hugging Face', 'LangChain', 'FastAPI', 'PGVector', 'Streamlit'],
          githubUrl: 'https://github.com/sophiachen/radiology-multimodal-rag',
          liveUrl: 'https://med-vision-rag.streamlit.app',
          suggestedSkillIds: ['ai-ml-engineering', 'skill-ml-python', 'ai-nlp-transformers'],
          suggestedSkillNames: ['Generative AI & LLM', 'Python ML & Deep Learning', 'NLP & Transformers'],
          difficulty: 'Capstone',
          learningOutcomes: [
            'Fine-tuned Vision Transformer achieving 94.2% AUC on CheXpert radiograph dataset.',
            'Constructed sub-180ms hybrid vector retrieval with biomedical citation attribution.',
            'Built hallucination guardrail evaluation using RAGAS benchmark.'
          ],
        ),
        ProjectShowcase(
          id: 'proj-aiml-2',
          title: 'Real-Time Multi-Camera Highway Traffic Object Tracker',
          streamCode: 'BTech-AIML',
          streamName: 'Artificial Intelligence & Machine Learning',
          category: 'Industry Project',
          description: 'Edge-deployed YOLOv8 + DeepSORT vehicle and pedestrian tracking pipeline optimized with TensorRT for 45 FPS inference.',
          techStack: ['Python', 'OpenCV', 'YOLOv8', 'DeepSORT', 'TensorRT', 'CUDA'],
          githubUrl: 'https://github.com/sophiachen/highway-traffic-tracker',
          suggestedSkillIds: ['ai-computer-vision', 'software-python'],
          suggestedSkillNames: ['Computer Vision & YOLO', 'Python Engineering'],
          difficulty: 'Advanced',
          learningOutcomes: [
            'Eliminated vehicle ID-switching errors under occlusion using DeepSORT Kalman filtering.',
            'Compiled FP16 TensorRT engine achieving 3x speedup on Nvidia Jetson Orin.'
          ],
        ),
      ],
    ),
    EducationStream(
      code: 'BTech-ECE',
      name: 'Electronics & Communication Engineering',
      category: 'Engineering',
      icon: 'developer_board',
      description: 'Embedded firmware, FreeRTOS microcontrollers, FPGA synthesis, VLSI design, and IoT wireless communication protocols.',
      coreDomains: ['Embedded Systems', 'VLSI & Verilog', 'IoT Protocols', 'Signal Processing', 'PCB Design'],
      recommendedSkillIds: [
        'ee-embedded-microcontroller',
        'ee-vlsi-verilog',
        'software-cpp',
        'software-python'
      ],
      curatedProjects: [
        ProjectShowcase(
          id: 'proj-ece-1',
          title: 'Industrial IoT Edge Gateway with FreeRTOS & MQTT over TLS',
          streamCode: 'BTech-ECE',
          streamName: 'Electronics & Communication Engineering',
          category: 'Capstone',
          description: 'STM32F4 + ESP32 dual-core IoT sensor hub monitoring industrial vibrations, featuring AES-128 hardware encryption and OTA firmware update.',
          techStack: ['C/C++', 'FreeRTOS', 'STM32CubeIDE', 'KiCad', 'MQTT-TLS', 'AWS IoT'],
          githubUrl: 'https://github.com/embedded-eng/industrial-iot-gateway',
          suggestedSkillIds: ['ee-embedded-microcontroller', 'software-cpp'],
          suggestedSkillNames: ['Embedded Microcontroller Systems', 'C++ High Performance'],
          difficulty: 'Capstone',
          learningOutcomes: [
            'Engineered 4-layer impedance-matched KiCad PCB with isolated power planes.',
            'Wrote deterministic FreeRTOS queue synchronization with zero buffer overrun under 1kHz sampling.'
          ],
        ),
      ],
    ),
    EducationStream(
      code: 'BCA',
      name: 'Bachelor of Computer Applications',
      category: 'Computer Applications',
      icon: 'apps',
      description: 'Application development, modern web technologies, relational databases, cross-platform mobile apps, and enterprise Java.',
      coreDomains: ['Web Application Dev', 'Mobile Apps', 'Database Systems', 'Java Programming', 'Cloud Basics'],
      recommendedSkillIds: [
        'skill-react-18',
        'software-node',
        'database-engineering',
        'mobile-development',
        'software-java-spring'
      ],
      curatedProjects: [
        ProjectShowcase(
          id: 'proj-bca-1',
          title: 'Full-Stack University Campus ERP & Examination Portal',
          streamCode: 'BCA',
          streamName: 'Bachelor of Computer Applications',
          category: 'Capstone',
          description: 'Multi-tenant student information system with attendance tracking, grade calculation, online fee payments, and automated PDF report generation.',
          techStack: ['React', 'Node.js', 'Express', 'MySQL', 'Tailwind CSS', 'Razorpay API'],
          githubUrl: 'https://github.com/bca-student/campus-erp-system',
          suggestedSkillIds: ['skill-react-18', 'software-node', 'database-engineering'],
          suggestedSkillNames: ['React 18', 'Node.js & Express', 'Database Architecture'],
          difficulty: 'Capstone',
          learningOutcomes: [
            'Structured normalized 3NF database schema handling 20,000+ student records.',
            'Integrated secure role-based access control for students, faculty, and administrators.'
          ],
        ),
      ],
    ),
  ];

  static List<Skill> getSkillsForStream(String streamCode, List<Skill> allSkills) {
    final stream = streams.firstWhere(
      (s) => s.code == streamCode,
      orElse: () => streams.first,
    );
    return allSkills.where((skill) {
      return stream.recommendedSkillIds.contains(skill.id) ||
          skill.streamCode == streamCode ||
          (skill.domain != null &&
              skill.domain!.toLowerCase().contains(stream.name.toLowerCase().split(' ').first));
    }).toList();
  }

  static List<ProjectShowcase> getProjectsForStream(String streamCode) {
    final stream = streams.firstWhere(
      (s) => s.code == streamCode,
      orElse: () => streams.first,
    );
    return stream.curatedProjects;
  }

  static List<ProjectShowcase> getAllProjects() {
    return streams.expand((s) => s.curatedProjects).toList();
  }
}
