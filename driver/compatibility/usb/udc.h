#pragma once
#ifdef __cplusplus
extern "C" {
#endif
struct libusb_device;
typedef void (*udc_complete)(void *, int, int);
void *udc_join(unsigned long long session);
void udc_leave(void *client);
int udc_submit(void *client, void *context, unsigned char *data, int length, int input, udc_complete done);
int udc_cancel(void *client, void *context);

struct udc_input_filter {
  unsigned char endpoint;
  int gain;
  int left_radius;
  int right_radius;
  unsigned char mapping[10];
  unsigned char custom;
  unsigned char travel[8];
  unsigned char trigger_curve[7];
};

void udc_configure(struct libusb_device *device, struct udc_input_filter *filter, unsigned char *ifaceNumber,
                   unsigned char *output);
void udc_correct(const struct udc_input_filter *filter, unsigned char *data, int length);
#ifdef __cplusplus
}
#endif
