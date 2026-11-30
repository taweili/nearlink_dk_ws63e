/*
 * hello_world_example.c — NearLink_DK_WS63E (WS63E) LiteOS sample.
 *
 * SPDX-License-Identifier: GPL-3.0-only
 *
 * Prints a greeting on the 115200 8N1 console (CH341 USB-UART):
 *   start hello world example
 *   hello world from NearLink_DK_WS63E
 * once per second. Adapted from the SDK's
 * src/application/samples/peripheral/helloworld sample.
 *
 * The print period can be overridden from the SDK Kconfig symbol
 * CONFIG_HELLO_WORLD_PRINT_PERIOD_MS (see Kconfig in this directory).
 */

#include "common_def.h"
#include "soc_osal.h"
#include "app_init.h"

#ifdef CONFIG_HELLO_WORLD_PRINT_PERIOD_MS
#define HELLO_WORLD_PRINT_PERIOD_MS   CONFIG_HELLO_WORLD_PRINT_PERIOD_MS
#else
#define HELLO_WORLD_PRINT_PERIOD_MS   1000
#endif

#define HELLO_WORLD_TASK_STACK_SIZE   0x1000
#define HELLO_WORLD_TASK_PRIORITY     26

static void *hello_world_task(const char *arg)
{
    unused(arg);

    osal_printk("start hello world example\r\n");
    for (;;) {
        osal_printk("hello world from NearLink_DK_WS63E\r\n");
        osal_msleep(HELLO_WORLD_PRINT_PERIOD_MS);
    }
    return NULL;
}

static void hello_world_entry(void)
{
    osal_task *task_handle = NULL;

    osal_kthread_lock();
    task_handle = osal_kthread_create((osal_kthread_handler)hello_world_task, 0,
                                      "HelloWorldTask", HELLO_WORLD_TASK_STACK_SIZE);
    if (task_handle != NULL) {
        osal_kthread_set_priority(task_handle, HELLO_WORLD_TASK_PRIORITY);
    }
    osal_kthread_unlock();
}

/* Run the hello_world_entry. */
app_run(hello_world_entry);
