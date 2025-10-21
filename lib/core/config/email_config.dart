class EmailConfig {
  // Gmail SMTP Configuration
  static const String smtpHost = 'smtp.gmail.com';
  static const int smtpPort = 587;
  
  // Gmail credentials
  static const String senderEmail = 'kyantymah2000@gmail.com';
  static const String senderPassword = 'pzyrnqdwoawzfljg';
  static const String senderName = 'WayFarer';
  
  // EmailJS Configuration
  static const String emailJSServiceId = 'service_quu02vf';
  static const String emailJSTemplateId = 'template_0jhidui';
  static const String emailJSPublicKey = 'b3MyoAG1mmOeN761N';
  static const String emailJSSenderEmail = 'kyantymah2000@gmail.com';
  
  // Instructions for EmailJS setup:
  // 1. Go to https://www.emailjs.com/
  // 2. Create an account and add an email service (Gmail)
  // 3. Create an email template with these exact variables:
  //    - {{to_email}} - recipient email
  //    - {{otp_code}} - the OTP code
  //    - {{app_name}} - application name
  //    - {{message}} - email message content
  // 4. Get your Service ID, Template ID, and Public Key
  // 5. Make sure your EmailJS template uses {{to_email}} not {{user_email}}
  
  // Template example:
  // Subject: {{app_name}} - OTP Verification
  // Body: 
  // Hello,
  // {{message}}
  // 
  // Best regards,
  // {{app_name}} Team
}