from django.shortcuts import render
from django.contrib.auth import get_user_model
from django.conf import settings

from xml.etree import ElementTree

def callbackfunction(tree):
    """
    Retrieve the user data from the CAS auth tree
    """
    ElementTree.register_namespace('cas', 'http://www.yale.edu/tp/cas')
    ns = { 'cas': 'http://www.yale.edu/tp/cas' }

    username = tree[0].find('cas:user', ns).text

    attribs = tree[0].find('cas:attributes', ns)

    email = attribs.find('cas:mail', ns).text
    first_name = attribs.find('cas:profile_name_first', ns).text
    last_name = attribs.find('cas:profile_name_last', ns).text
    #timezone = attribs.find('cas:timezone', ns).text
    groups = [group.text for group in attribs.findall('cas:drupal_roles', ns)]

    User = get_user_model()
    user, _ = User.objects.get_or_create(username=username, password='')

    if settings.CAS_SUPERUSER_GROUP in groups:
        user.is_superuser = True
    else:
        user.is_superuser = False

    user.email = email
    user.first_name = first_name
    user.last_name = last_name
    #user.hyperkitty_profile.timezone = timezone
    user.save()
