# clipboard-to-whatsapp-or-ntfy
## Short Intro
This is a simple Bash script to send a text (by default picks up the clipboard) to a recipient over whatsapp using Evolution API. In case evolution api is not accessible, it used https://ntfy.sh as a backup to send the text via a notification to my phone - and from there i can copy and send it to anyone i want. 

Currently it works for text only, but will be adding option to send files as well in the future. 

### Inspiration for this program: 
This script is inspired from the Apple Ecosystem where you can simply copy a text on any device and paste on another device. In this case, when we copy a text and press the assigned hotkey, the text will be delivered to all your mobile devices via Whatsapp or ntfy. 

## How to use
- All the variables are hardcoded in the top section of the main file . You will need to update the variables in the file. 
- You should also assign a keyboard shortcut that will trigger this script.
- For quicker workflow, I have assigned a default sender and a default recipient. The default recipient, in my case, is a whatsapp group with all my whatsapp numbers as members, so that the text is available to all my mobile devices.
- Optionally, You should also define the default ntfy.sh channel on which to recieve the notifications , in case the script fails to send over Evolution API
- You will need to download the ntfy.sh app from the app store on your mobile phones & subscribe to the channel on which you will be sending the data. 

## Miscellaneous Information: 
- I am not an expert coder, but just a tech enthusiast. I had the original idea an used AI to implement into a script that i could use.
- I implemented this script on Linux mint, but I'm sure this could be easily used on Windows as well (with some minor workarounds)
- Instead of Evolution API, you can use any other similar solution. There are some paid services too (often called Unofficial Whatsapp API), where you can connect your whatsapp number by scanning you QR code and then access that whatsapp number using API endpoints provided by the service providers. 

## Workflow
1. Optional Step - You copy any text
2. You press the shortcut key that you assigned - a pop up window will appear asking for the text to send. The clipboard text will be autofilled by default.
     <img width="1071" height="583" alt="1" src="https://github.com/user-attachments/assets/f1678fc7-1a86-42de-83ca-603b8f3a0cd9" />
3. Once you confirm the text and press enter, a second window pops up asking for the whatsapp number from which to send. There is a list from which you can select (list is hardcoded in the main code.)
   <img width="1039" height="579" alt="2" src="https://github.com/user-attachments/assets/cf19a4ad-a5a5-49c6-95ec-1190dce95360" />
4. Once you confirm the sender number, a third window pops up asking for the recipient phone number.
   - By default, it has a country code prefilled (91 for India in my case).
   - If you leave it unchanged, it picks up the default recipient (in my case - a common whatsapp group with all my whatsapp numbers as members)
   - If you clear it out, it will bypass the Whatsapp (Evolution API) altogether & directly deliver the text to ntfy.sh channel. 
     <img width="1038" height="524" alt="3" src="https://github.com/user-attachments/assets/6c545a94-5586-4ee0-9262-8473b6616fcd" />
5. In case it fails to send via Whatsapp (Evolution API), it automatically falls back to sending via Ntfy.sh channel
