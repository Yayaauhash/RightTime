abstract final class FormValidators {
  static String? email(String? value) {
    final email = value?.trim() ?? '';
    return RegExp(r'^\S+@\S+\.\S+$').hasMatch(email)
        ? null
        : 'Enter a valid email address.';
  }

  static String? password(String? value) =>
      value != null && value.length >= 6 ? null : 'Use at least 6 characters.';

  static String? required(String? value, String label) =>
      value == null || value.trim().isEmpty ? '$label is required.' : null;

  static String? request({
    required String requesterId,
    required String tutorId,
    required String subject,
    required String preferredTime,
  }) {
    if (requesterId.isEmpty || tutorId.isEmpty || tutorId == requesterId) {
      return 'Choose another user.';
    }
    if (subject.trim().isEmpty || subject.trim().length > 100) {
      return 'Subject must contain 1 to 100 characters.';
    }
    if (preferredTime.trim().isEmpty || preferredTime.trim().length > 200) {
      return 'Preferred time must contain 1 to 200 characters.';
    }
    return null;
  }
}
