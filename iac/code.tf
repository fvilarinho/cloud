resource "tls_private_key" "code" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "local_sensitive_file" "code_private_key" {
  filename = "../etc/code/id_rsa"
  content  = tls_private_key.code.private_key_openssh

  depends_on = [ tls_private_key.code ]
}

resource "local_sensitive_file" "code_public_key" {
  filename = "../etc/code/id_rsa.pub"
  content  = tls_private_key.code.public_key_openssh

  depends_on = [ tls_private_key.code ]
}
