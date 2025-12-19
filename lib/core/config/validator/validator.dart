final emailRegex = RegExp(r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$');

final passRegex = RegExp(
    r'^(?=.*[A-Z])(?=.*[a-z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$');

final RegExp priceRegExp = RegExp(r'^\d+(\.\d{1,2})?$');

final RegExp stockRegExp = RegExp(r'^\d+$');

final RegExp nameRegExp = RegExp(r"^[a-zA-Z]+(?:\s+[a-zA-Z'-]+)*$");

RegExp phoneRegex = RegExp(r'^[+]?[\d\s\-\(\)]+');

final RegExp addressRegExp = RegExp(r"^[a-zA-Z0-9\s\-\.,#/]+$");
