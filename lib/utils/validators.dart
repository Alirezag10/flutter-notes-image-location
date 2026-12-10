String? validateTitle(String? value) {
  if (value == null || value.trim().isEmpty) {
    return 'عنوان یادداشت را وارد کنید.';
  }
  if (value.trim().length > 160) return 'عنوان باید حداکثر ۱۶۰ نویسه باشد.';
  return null;
}
