resource "google_compute_instance" "apache_server" {
  name         = "bank-server"
  machine_type = "f1-micro"
  zone         = "us-central1-a"

  # This tag is the "link" to the firewall
  tags = ["http-server"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    access_config {
      # This provides the Public IP
    }
  }

  metadata_startup_script = <<-EOF
    #!/bin/bash
    apt-get update
    apt-get install -y apache2
    systemctl start apache2
    systemctl enable apache2
    echo "<h1>Welcome to the Bank of Athos</h1>" > /var/www/html/index.html
  EOF
}

resource "google_compute_firewall" "allow_http" {
  name    = "allow-http"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["80"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["http-server"]
}
output "website_url" {
  value = "http://${google_compute_instance.apache_server.network_interface.0.access_config.0.nat_ip}"
}