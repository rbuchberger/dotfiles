if (uwsm check may-start -q | complete).exit_code == 0 {
  exec uwsm start default
}
