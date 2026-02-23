terraform {
  backend "gcs" {
    bucket  = "bankofathosbucket" # Use the exact name you used in the command above
    prefix  = "terraform/state"
  }
}