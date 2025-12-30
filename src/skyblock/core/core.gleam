pub type SignUp {
  SignUp(email: String, name: String, password: String, repeat_password: String)
}

pub type SignIn {
  SignIn(email: String, password: String)
}
