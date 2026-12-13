{ ... }:

{
  # force the value, else it may dynamically choose (e.g.,)
  # a user value (1003).

  # If the user already exists with a dynamically assigned UID, NixOS will not
  # renumber it automatically — an existing user keeps its current UID. You'll
  # need to delete the user first (sudo userdel dnscache; sudo groupdel
  # dnscache) before switching, so it gets recreated with the new UID.
  users.users.dnscache.uid = 2004;
}
