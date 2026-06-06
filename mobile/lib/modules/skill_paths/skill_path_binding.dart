import 'skill_path_controller.dart';

/// Binding for skill paths module - handles dependency injection
class SkillPathBinding {
  SkillPathBinding._();

  /// Creates and returns a SkillPathController instance
  static SkillPathController createController() {
    return SkillPathController();
  }
}

