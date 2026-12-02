#include "commons_scholar.h"
#include <assert.h>

int main(void) {
    char buf[128];
    scholar_url_encode("40 nm RRAM", buf, sizeof(buf));
    assert(strcmp(buf, "40%20nm%20RRAM") == 0);
    assert(strcmp(COMMONS_SCHOLAR_SDK_VERSION, "0.61.0") == 0);
    return 0;
}
