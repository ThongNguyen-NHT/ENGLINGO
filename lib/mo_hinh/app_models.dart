enum UserRole { admin, user }

class UserAccount {
  final String? uid;
  final String username;
  final String name;
  final String email;
  final String password;
  final UserRole role;
  final int? age;
  final String? address;
  final String? avatarUrl;
  final bool isLocked;

  UserAccount({
    this.uid,
    required this.username,
    required this.name,
    required this.email,
    required this.password,
    required this.role,
    this.age,
    this.address,
    this.avatarUrl,
    this.isLocked = false,
  });

  UserAccount copyWith({
    String? uid,
    String? username,
    String? name,
    String? email,
    String? password,
    UserRole? role,
    int? age,
    String? address,
    String? avatarUrl,
    bool? isLocked,
  }) {
    return UserAccount(
      uid: uid ?? this.uid,
      username: username ?? this.username,
      name: name ?? this.name,
      email: email ?? this.email,
      password: password ?? this.password,
      role: role ?? this.role,
      age: age ?? this.age,
      address: address ?? this.address,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      isLocked: isLocked ?? this.isLocked,
    );
  }

  Map<String, dynamic> toJson() => {
    'uid': uid,
    'email': email,
    'displayName': name,
    'role': role == UserRole.admin ? 'admin' : 'user',
    'age': age,
    'address': address,
    'avatarUrl': avatarUrl,
    'isLocked': isLocked,
  };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
    uid: json['uid'],
    username: json['email'] ?? '',
    name: json['displayName'] ?? '',
    email: json['email'] ?? '',
    password: '',
    role: json['role'] == 'admin' ? UserRole.admin : UserRole.user,
    age: json['age'],
    address: json['address'],
    avatarUrl: json['avatarUrl'],
    isLocked: json['isLocked'] ?? false,
  );
}

class Word {
  final String english;
  final String vietnamese;
  final String example;

  Word({
    required this.english,
    required this.vietnamese,
    required this.example,
  });

  Map<String, dynamic> toJson() => {
    'english': english,
    'vietnamese': vietnamese,
    'example': example,
  };

  factory Word.fromJson(Map<String, dynamic> json) => Word(
    english: json['english'],
    vietnamese: json['vietnamese'],
    example: json['example'],
  );
}

class Topic {
  final String name;
  final String icon;
  final List<Word> words;

  Topic({
    required this.name,
    required this.icon,
    required this.words,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'icon': icon,
    'words': words.map((w) => w.toJson()).toList(),
  };

  factory Topic.fromJson(Map<String, dynamic> json) => Topic(
    name: json['name'],
    icon: json['icon'],
    words: (json['words'] as List).map((w) => Word.fromJson(w)).toList(),
  );
}

class GrammarLesson {
  final String title;
  final String description;
  final String content;

  GrammarLesson({
    required this.title,
    required this.description,
    required this.content,
  });

  Map<String, dynamic> toJson() => {
    'title': title,
    'description': description,
    'content': content,
  };

  factory GrammarLesson.fromJson(Map<String, dynamic> json) => GrammarLesson(
    title: json['title'],
    description: json['description'],
    content: json['content'],
  );
}
